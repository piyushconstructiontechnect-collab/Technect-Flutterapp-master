import 'dart:developer';

import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/AddManufacturerAddress/services/add_manufacturer_address_service.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class AddManufacturerAddressController extends GetxController {
  RxBool isLoading = false.obs;

  RxString shipAddress = "".obs;

  FocusNode googleFocusNode = FocusNode();
  final TextEditingController searchController = TextEditingController();
  final TextEditingController addressNameController = TextEditingController();
  final TextEditingController landmarkController = TextEditingController();
  RxBool isEditMode = false.obs;
  RxString editAddressId = ''.obs;

  RxBool isSearching = false.obs;
  RxString selectedAddress = ''.obs;

  RxBool isFullScreenMap = false.obs;
  void toggleFullScreen() {
    isFullScreenMap.value = !isFullScreenMap.value;
  }

  GoogleMapController? mapController;
  Rx<LatLng> currentPosition = const LatLng(21.1702, 72.8311).obs;
  RxDouble mapZoom = 14.0.obs;
  Rx<MapType> mapType = MapType.normal.obs;

  RxString selectedAddressType = 'Manufacturing Unit'.obs;

  void setAddressType(String type) {
    selectedAddressType.value = type;
  }

  @override
  void onInit() {
    super.onInit();
    _checkEditMode();
    _getCurrentLocation();
  }

  @override
  void onClose() {
    searchController.dispose();
    addressNameController.dispose();
    landmarkController.dispose();
    super.onClose();
  }

  void _checkEditMode() {
    final arguments = Get.arguments;
    if (arguments != null && arguments['isEdit'] == true) {
      isEditMode.value = true;
      editAddressId.value = (arguments['addressId'] ?? 0).toString();
      addressNameController.text = arguments['addressName'] ?? '';
      landmarkController.text = arguments['landmark'] ?? '';
      selectedAddress.value = arguments['fullAddress'] ?? '';
      searchController.text = arguments['fullAddress'] ?? '';

      if (arguments['latitude'] != null && arguments['longitude'] != null) {
        try {
          final lat = double.parse(arguments['latitude']);
          final lng = double.parse(arguments['longitude']);
          currentPosition.value = LatLng(lat, lng);
        } catch (e) {
          // NO Error
        }
      }

      if (arguments['addressType'] != null) {
        selectedAddressType.value = arguments['addressType'];
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      isLoading.value = true;

      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        SnackBars.errorSnackBar(
          content:
              'Location services are disabled. Please enable location services.',
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          SnackBars.errorSnackBar(content: 'Location permissions are denied.');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        SnackBars.errorSnackBar(
          content: 'Location permissions are permanently denied.',
        );
        return;
      }

      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      currentPosition.value = LatLng(position.latitude, position.longitude);

      if (mapController != null) {
        mapController!.animateCamera(
          CameraUpdate.newLatLng(currentPosition.value),
        );
      }

      _getAddressFromCoordinates(position.latitude, position.longitude);
    } catch (e) {
      SnackBars.errorSnackBar(content: 'Error getting current location: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> goToCurrentLocation() async {
    await _getCurrentLocation();
  }

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  void onCameraMove(CameraPosition position) {
    currentPosition.value = position.target;
  }

  void onCameraIdle() {
    if (isSearching.value == false) {
      searchController.clear();
      _getAddressFromCoordinates(
        currentPosition.value.latitude,
        currentPosition.value.longitude,
      );
    } else {
      isSearching.value = false;
    }
  }

  Future<void> _getAddressFromCoordinates(double lat, double lng) async {
    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(
        lat,
        lng,
      );
      if (placemarks.isNotEmpty) {
        final Placemark place = placemarks[0];
        final String address =
            '${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.country}';
        selectedAddress.value = address;

        // Auto-fill the search text field unless in edit mode with a pre-existing value
        if (!isEditMode.value || searchController.text.isEmpty) {
          searchController.text = address;
        }
      }
    } catch (e) {
      selectedAddress.value = 'Address not found';
    }
  }

  bool _validateForm() {
    if (addressNameController.text.trim().isEmpty) {
      SnackBars.errorSnackBar(content: 'Please enter address name');
      return false;
    }

    if (landmarkController.text.trim().isEmpty) {
      SnackBars.errorSnackBar(content: 'Please enter landmark');
      return false;
    }

    return true;
  }

  Future<void> submitManufacturerAddress() async {
    if (!_validateForm()) return;

    try {
      isLoading.value = true;

      final Map<String, dynamic> manufacturerAddress = {
        "address_name": addressNameController.text.trim(),
        "address_type": selectedAddressType.value,
        "full_address": selectedAddress.value,
        "landmark": landmarkController.text.trim(),
        "latitude": currentPosition.value.latitude,
        "longitude": currentPosition.value.longitude,
        "is_default": true,
      };
      log(manufacturerAddress.toString());
      if (isEditMode.value) {
        await AddManufacturerAddressService.updateManufacturerAddress(
          editAddressId.value,
          manufacturerAddress,
        );
      } else {
        await AddManufacturerAddressService.submitManufacturerAddress(
          manufacturerAddress,
        );
      }

      await Get.find<CommonController>().fetchProfileData();

      Get.back();
    } catch (e) {
      // No error
    } finally {
      isLoading.value = false;
    }
  }
}
