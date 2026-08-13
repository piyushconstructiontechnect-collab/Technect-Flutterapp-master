import 'package:construction_technect/app/core/apiManager/manage_api.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/views/sign_up_details_view.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpPassword/views/sign_up_location_bottom_sheet.dart';
import 'package:construction_technect/app/modules/Authentication/basic_info/views/basic_info_view.dart';
import 'package:construction_technect/app/modules/Authentication/login/views/login_view.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

class OnBoardingController extends GetxController with WidgetsBindingObserver {
  final ManageApi _manageApi = Get.find<ManageApi>();

  bool waitingForSettings = false;
  bool hasShownInitialPermission = false;

  late GoogleMapController mapController;

   LatLng initialPosition =  const LatLng(12.9166, 77.6101);

  RxString locationName = "Fetching location...".obs;
  RxString locationAddress = "".obs;
  RxBool isLoadingAddress = false.obs;
  RxBool isSettingLocation = false.obs;

  // ✅ Address fields
  RxString addressLine1 = "".obs;
  RxString addressLine2 = "".obs;
  RxString city = "".obs;
  RxString state = "".obs;
  RxString pincode = "".obs;
  RxString country = "".obs;
  RxDouble latitude = 0.0.obs;
  RxDouble longitude = 0.0.obs;

  final TextEditingController searchController = TextEditingController();

  Future<dynamic> openSelectLocationSheet() async {
    final result = await showModalBottomSheet(
      context: Get.context!,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) => const SelectLocationSheet(),
    );

    return result; // return true / false
  }

  Future<void> getAddressFromLatLng(LatLng position) async {
    isLoadingAddress.value = true;
    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty) {
        final Placemark place = placemarks.first;

        // ✅ Save all fields
        locationName.value = place.name ?? place.subLocality ?? "Unknown";
        addressLine1.value = "${place.street ?? ''}, ${place.subLocality ?? ''}";
        addressLine2.value = place.subAdministrativeArea ?? "";
        city.value = place.locality ?? "";
        state.value = place.administrativeArea ?? "";
        pincode.value = place.postalCode ?? "";
        country.value = place.country ?? "";
        latitude.value = position.latitude;
        longitude.value = position.longitude;

        locationAddress.value =
            "${addressLine1.value}, ${city.value}, ${state.value} ${pincode.value}";
      }
    } catch (e) {
      locationName.value = "Unable to fetch location";
      locationAddress.value = "";
    } finally {
      isLoadingAddress.value = false;
    }
  }

  Future<void> goToCurrentLocation() async {
    try {
      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
       final LatLng currentLatLng = LatLng(position.latitude, position.longitude);
      initialPosition=currentLatLng;
      mapController.animateCamera(CameraUpdate.newLatLng(currentLatLng));
      getAddressFromLatLng(currentLatLng);
    } catch (e) {
      SnackBars.errorSnackBar(content: "Failed to get location");
    }
  }

  // ✅ Set Location API call
  Future<void> setLocation() async {
    if (isLoadingAddress.value) {
      SnackBars.errorSnackBar(content: "Please wait, fetching location...");
      return;
    }

    isSettingLocation.value = true;

    try {
      final Map<String, dynamic> body = {
        "label": locationName.value,
        "addressLine1": addressLine1.value,
        "addressLine2": addressLine2.value,
        "city": city.value,
        "state": state.value,
        "pincode": pincode.value,
        "country": country.value,
        "latitude": latitude.value,
        "longitude": longitude.value,
        "isDefault": false,
      };

      final response = await _manageApi.postObject(
        url: APIConstants.setLocation, // ✅ your API endpoint
        body: body,
      );

      if (response != null && response['success'] == true) {
        SnackBars.successSnackBar(content: "Location set successfully!");
        Get.back(result: true); // ✅ close sheet and return result
      } else {
        SnackBars.errorSnackBar(content: response?['message'] ?? "Failed to set location");
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: "Something went wrong");
    } finally {
      isSettingLocation.value = false;
    }
  }

  @override
  void onReady() {
    super.onReady();
    _handleInitialPermission();
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this); // ✅
    Future.delayed(const Duration(microseconds: 100),()async{
     await goToCurrentLocation();
    });
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this); // ✅
    super.onClose();
  }

  // ✅ User settings se wapas aaye to call hoga
  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed && waitingForSettings) {
      waitingForSettings = false;

      final PermissionStatus status = await Permission.locationWhenInUse.status;

      if (status.isGranted) {
        // ✅ permission mil gayi — sheet open karo
        // Get.back(); // close permission sheet
        Navigator.of(Get.context!).pop();
        await Future.delayed(const Duration(milliseconds: 300));
        showModalBottomSheet(
          context: Get.context!,
          isScrollControlled: true,
          enableDrag: false,
          backgroundColor: Colors.transparent,
          builder: (context) => const SelectLocationSheet(),
        );
      } else {
        SnackBars.errorSnackBar(content: "Please enable location from settings manually");
      }
    }
  }

  /// ==============================
  /// INITIAL PERMISSION FLOW
  /// ==============================
  Future<void> _handleInitialPermission() async {
    await Future.delayed(const Duration(seconds: 2));

    final PermissionStatus status = await Permission.locationWhenInUse.status;

    if (status.isDenied) {
      final PermissionStatus result = await Permission.locationWhenInUse.request();

      if (result.isDenied) {
        // ❌ User clicked Don't Allow
        showLocationPermissionSheet(); // FIRST IMAGE
      }
    }
    if (status.isPermanentlyDenied) {
      showLocationPermissionSheet();
    }
  }

  /// ==============================
  /// WHEN USER TRIES FEATURE AGAIN
  /// ==============================
  Future<void> checkLocationAndProceed() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      Get.snackbar("Location Disabled", "Please enable location services");
      await Geolocator.openLocationSettings();
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        // ❌ User denied again while using app
        showLocationPermissionSheet(); // FIRST IMAGE
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      showLocationPermissionSheet(); // FIRST IMAGE
      return;
    }

    // ✅ Permission granted
    _openMapScreen(); // SECOND SCREEN
  }

  /// ==============================
  /// FIRST IMAGE - LOCATION PERMISSION BOTTOMSHEET
  /// ==============================
  void _openLocationPermissionBottomSheet() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Location Permission is Off",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "Enable location to find nearby services faster.",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                Get.back();

                final PermissionStatus result = await Permission.locationWhenInUse.request();

                if (result.isGranted) {
                  _openMapScreen(); // Open second screen
                } else if (result.isPermanentlyDenied) {
                  openAppSettings();
                }
              },
              child: const Text("Enable"),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  /// ==============================
  /// SECOND SCREEN - MAP LOCATION SCREEN
  /// ==============================
  void _openMapScreen() {
    Get.to(() => const SelectDeliveryLocationScreen());
  }

  void showBottomSheet() {
    Get.bottomSheet(
      SignUpLocationBottomSheet(),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      enableDrag: false,
    );
  }

  void showBasicInfoBottomSheet() {
    Get.bottomSheet(BasicInfoBottomSheet(), isScrollControlled: true, ignoreSafeArea: false);
  }

  void showLoginBottomSheet() {
    showModalBottomSheet(
      context: Get.context!,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          width: double.maxFinite,
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.90),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: const SingleChildScrollView(
            padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 16),
            child: LoginView(),
          ),
        ),
      ),
    );
  }

  void openLocationBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) => const SelectLocationSheet(),
    );
  }

  void showLocationPermissionSheet() {
    showModalBottomSheet(
      context: Get.context!,
      // ✅
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// ✅ Handle Bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            const SizedBox(height: 16),

            /// ✅ Image
            Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(Asset.locationImage, fit: BoxFit.contain),
              ),
            ),

            const SizedBox(height: 16),

            /// ✅ Location Permission Off
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  const Text(
                    "Location Permission is Off",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Enable location to find nearby verified Merchants or Connectors for faster work progress.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.5),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            /// ✅ Use Current Location
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.my_location_outlined, size: 20, color: Colors.grey.shade600),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      "Use my Current Location",
                      style: TextStyle(fontSize: 14, color: Colors.black87),
                    ),
                  ),

                  /// ✅ Enable Button
                  GestureDetector(
                    onTap: () async {
                      final PermissionStatus status = await Permission.locationWhenInUse.status;

                      if (status.isGranted) {
                        // ✅ already granted
                        Get.back();
                        await Future.delayed(const Duration(milliseconds: 300));
                        showModalBottomSheet(
                          context: Get.context!,
                          isScrollControlled: true,
                          enableDrag: false,
                          backgroundColor: Colors.transparent,
                          builder: (context) => const SelectLocationSheet(),
                        );
                      } else {
                        // ✅ settings open karo
                        waitingForSettings = true; // ✅ flag set
                        await openAppSettings();
                      }
                      // final bool opened = await openAppSettings();
                      // if(opened) {
                      //   Navigator.pop(context);
                      //   await Future.delayed(const Duration(milliseconds: 100));
                      //   showModalBottomSheet(
                      //     context: context,
                      //     isScrollControlled: true,
                      //     enableDrag: false,
                      //     backgroundColor: Colors.transparent,
                      //     builder: (context) => const SelectLocationSheet(),
                      //   );
                      // }
                      // else{
                      //   SnackBars.errorSnackBar(
                      //         content: "Please enable location from settings manually",
                      //       );
                      // }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B2F62),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        "Enable",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            /// ✅ Search Location TextField
            SizedBox(
              height: 48,
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Search your Location",
                  hintStyle: TextStyle(fontSize: 14, color: Colors.grey.shade400),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  prefixIcon: Icon(Icons.search_rounded, color: Colors.grey.shade500, size: 20),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF1B2F62)),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void showOtpErrorBanner({required String message}) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (Get.isSnackbarOpen) {
        Get.closeAllSnackbars();
      }

      Get.rawSnackbar(
        messageText: Row(
          children: [
            const Icon(Icons.info_outline_rounded, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red.shade400,
        borderRadius: 10,
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        snackPosition: SnackPosition.TOP,
      );
    });
  }
}

class SelectDeliveryLocationScreen extends StatelessWidget {
  const SelectDeliveryLocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select Location")),
      body: const Center(child: Text("Map Screen Here")),
    );
  }
}

class SelectLocationSheet extends StatelessWidget {
  const SelectLocationSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OnBoardingController>();

    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        children: [
          /// 🔹 HEADER
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            // decoration: const BoxDecoration(
            //   border: Border(
            //       bottom: BorderSide(color: Colors.grey, width: 0.5)),
            // ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  GestureDetector(onTap:() {
                    Navigator.pop(context);
                  }, child: const Icon(Icons.arrow_back)),
                  const SizedBox(width: 12),
                  const Text(
                    "Select Location",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),

          /// 🔹 SEARCH BAR
          // Padding(
          //   padding: const EdgeInsets.all(12),
          //   child: Container(
          //     height: 45,
          //     padding: const EdgeInsets.symmetric(horizontal: 12),
          //     decoration: BoxDecoration(
          //       color: Colors.grey.shade200,
          //       borderRadius: BorderRadius.circular(25),
          //     ),
          //     child: const Row(
          //       children: [
          //         Icon(Icons.search, color: Colors.grey),
          //         SizedBox(width: 10),
          //         Text("Search your Location",
          //             style: TextStyle(color: Colors.grey)),
          //       ],
          //     ),
          //   ),
          // ),

          /// 🔹 MAP AREA
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                /// ✅ Google Map
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: controller.initialPosition,
                    zoom: 16,
                  ),
                  onMapCreated: (mapCtrl) {
                    controller.mapController = mapCtrl;
                    controller.getAddressFromLatLng(controller.initialPosition);
                  },
                  gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                    Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
                  },
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,

                  // ✅ Drag start
                  onCameraMove: (position) {
                    controller.locationName.value = "Fetching location...";
                    controller.locationAddress.value = "";
                    controller.isLoadingAddress.value = true;
                  },

                  // ✅ Drag end — address fetch
                  onCameraIdle: () async {
                    final LatLng center = await controller.mapController.getLatLng(
                      ScreenCoordinate(
                        x: (MediaQuery.of(context).size.width / 2).round(),
                        y: (MediaQuery.of(context).size.height * 0.96 / 2).round(),
                      ),
                    );
                    controller.getAddressFromLatLng(center);
                  },
                ),

                /// ✅ Center Pin
                const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.location_pin, size: 45, color: Colors.amber),
                    SizedBox(height: 30),
                  ],
                ),

                Positioned(
                  top: 12,
                  left: 12,
                  right: 12,
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
                      ],
                    ),
                    child: TextField(
                      // controller: controller.searchController,
                      // onChanged: (value) =>. controller.searchPlaces(value),
                      decoration: InputDecoration(
                        hintText: "Search your Location",
                        hintStyle: TextStyle(fontSize: 14, color: Colors.grey.shade400),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: Colors.grey.shade500,
                          size: 20,
                        ),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),

                /// ✅ Tooltip
                Positioned(
                  top: 220,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xff243B6B),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      "Drag the map to adjust location",
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),

                /// ✅ Go to Current Location
                Positioned(
                  bottom: 16,
                  child: GestureDetector(
                    onTap: controller.goToCurrentLocation,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)],
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.my_location, color: Color(0xff243B6B)),
                          SizedBox(width: 8),
                          Text(
                            "Go to current location",
                            style: TextStyle(color: Color(0xff243B6B)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          /// 🔹 ADDRESS CARD
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey, width: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// ✅ Location Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(Icons.location_on_outlined, size: 20, color: Colors.black87),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Obx(() {
                        if (controller.isLoadingAddress.value) {
                          return const Row(
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              SizedBox(width: 8),
                              Text(
                                "Fetching location...",
                                style: TextStyle(fontSize: 13, color: Colors.grey),
                              ),
                            ],
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ✅ Location Name
                            Text(
                              controller.locationName.value,
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                            ),
                            const SizedBox(height: 4),
                            // ✅ Full Address
                            Text(
                              controller.locationAddress.value,
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        );
                      }),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                /// ✅ Set Location Button
                Obx(
                  () => SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: controller.isSettingLocation.value?MyColors.grey4: const Color(0xff243B6B),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed:
                          (controller.isLoadingAddress.value || controller.isSettingLocation.value)
                          ? null
                          : () {
                        controller.setLocation();
                        Navigator.pop(context, true);
                        Get.bottomSheet(
                          const SignUpDetailsView(),
                          backgroundColor: Colors.transparent,
                          isScrollControlled: true,
                        );
                        },
                      child: controller.isSettingLocation.value
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : const Text("Continue", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OtpVerificationScreen extends StatelessWidget {
  const OtpVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        // leading: IconButton(
        //   icon: const Icon(Icons.arrow_back_ios_new_rounded,
        //       color: Colors.black, size: 18),
        //   onPressed: () => Navigator.pop(context),
        // ),
        title: const Text(
          "OTP Verification",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black),
        ),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            // border: Border.all(
            //   color: Colors.blue.shade300,
            //   width: 1.5,
            // ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// ✅ Top Section — OTP Input
              const Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    // OTP TextField ya PIN input yahan
                    SizedBox(height: 80),
                  ],
                ),
              ),

              /// ✅ Dashed Divider
              // _buildDashedDivider(),

              /// ✅ Middle Section
              const Padding(
                padding: EdgeInsets.all(16),
                child: Column(children: [SizedBox(height: 80)]),
              ),

              /// ✅ Dashed Divider
              // _buildDashedDivider(),

              /// ✅ Bottom — OTP Verified Successfully
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Icon(
                    //   Icons.check_circle_outline_rounded,
                    //   color: Colors.green.shade500,
                    //   size: 18,
                    // ),
                    const SizedBox(width: 8),
                    Text(
                      "OTP Verified Successfully",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.green.shade500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ✅ Dashed Divider
  Widget _buildDashedDivider() {
    return LayoutBuilder(
      builder: (context, constraints) {
        const dashWidth = 6.0;
        const dashSpace = 4.0;
        final dashCount = (constraints.constrainWidth() / (dashWidth + dashSpace)).floor();
        return Row(
          children: List.generate(dashCount, (_) {
            return Container(
              width: dashWidth,
              height: 1.5,
              margin: const EdgeInsets.only(right: dashSpace),
              color: Colors.blue.shade200,
            );
          }),
        );
      },
    );
  }
}

class PuzzleLoadingScreen extends StatelessWidget {
  const PuzzleLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SizedBox(
        width: double.infinity,
        height: double.infinity, // ✅ full height
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // ✅ center
          children: [
            /// ✅ Puzzle Animation
            const PuzzleAnimationWidget(),

            const SizedBox(height: 24),

            /// ✅ Title
            const Text(
              "Connecting...",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black87),
            ),

            const SizedBox(height: 8),

            /// ✅ Subtitle
            Text(
              "Please wait while we connect you",
              style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }
}

class PuzzleAnimationWidget extends StatefulWidget {
  const PuzzleAnimationWidget({super.key});

  @override
  State<PuzzleAnimationWidget> createState() => _PuzzleAnimationWidgetState();
}

class _PuzzleAnimationWidgetState extends State<PuzzleAnimationWidget>
    with TickerProviderStateMixin {
  late AnimationController _controller1;
  late AnimationController _controller2;
  late AnimationController _controller3;
  late AnimationController _controller4;

  late Animation<Offset> _animation1;
  late Animation<Offset> _animation2;
  late Animation<Offset> _animation3;
  late Animation<Offset> _animation4;

  @override
  void initState() {
    super.initState();

    // ✅ Piece 1 — 10px upar jaye phir wapas aaye
    _controller1 = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _animation1 = TweenSequence<Offset>([
      TweenSequenceItem(
        tween: Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(0, -0.15), // ✅ 10px upar
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<Offset>(
          begin: const Offset(0, -0.15),
          end: Offset.zero, // ✅ wapas attach
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_controller1);

    // ✅ Piece 2 — 10px upar jaye phir wapas aaye
    _controller2 = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _animation2 = TweenSequence<Offset>([
      TweenSequenceItem(
        tween: Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(0, -0.15), // ✅ 10px upar
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<Offset>(
          begin: const Offset(0, -0.15),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_controller2);

    // ✅ Piece 3 — 10px niche jaye phir wapas aaye
    _controller3 = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _animation3 = TweenSequence<Offset>([
      TweenSequenceItem(
        tween: Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(0, 0.15), // ✅ 10px niche
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<Offset>(
          begin: const Offset(0, 0.15),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_controller3);

    // ✅ Piece 4 — 10px niche jaye phir wapas aaye
    _controller4 = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _animation4 = TweenSequence<Offset>([
      TweenSequenceItem(
        tween: Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(0, 0.15), // ✅ 10px niche
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<Offset>(
          begin: const Offset(0, 0.15),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_controller4);

    _startAnimation();
  }

  Future<void> _startAnimation() async {
    while (mounted) {
      // ✅ Piece 1 — upar jaye aur attach ho
      await _controller1.forward();
      _controller1.reset();

      // ✅ Piece 2 — upar jaye aur attach ho
      await _controller2.forward();
      _controller2.reset();

      // ✅ Piece 3 — niche jaye aur attach ho
      await _controller3.forward();
      _controller3.reset();

      // ✅ Piece 4 — niche jaye aur attach ho
      await _controller4.forward();
      _controller4.reset();

      // ✅ Thoda ruko phir repeat
      await Future.delayed(const Duration(milliseconds: 500));
    }
  }

  @override
  void dispose() {
    _controller1.dispose();
    _controller2.dispose();
    _controller3.dispose();
    _controller4.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const double pieceSize = 100.0;

    return SizedBox(
      width: pieceSize * 2,
      height: pieceSize * 2,
      child: Stack(
        children: [
          /// ✅ Piece 1 — top left (white)
          Positioned(
            top: 0,
            left: 0,
            child: SlideTransition(
              position: _animation1,
              child: CustomPaint(
                size: const Size(pieceSize, pieceSize),
                painter: PuzzlePiecePainter(
                  color: Colors.white,
                  rightBump: true,
                  bottomBump: true,
                ),
              ),
            ),
          ),

          /// ✅ Piece 2 — top right (yellow)
          Positioned(
            top: 0,
            left: pieceSize,
            child: SlideTransition(
              position: _animation2,
              child: CustomPaint(
                size: const Size(pieceSize, pieceSize),
                painter: PuzzlePiecePainter(
                  color: const Color(0xFFE5B30F),
                  bottomBump: true,
                  leftBump: true,
                ),
              ),
            ),
          ),

          /// ✅ Piece 3 — bottom left (yellow)
          Positioned(
            top: pieceSize,
            left: 0,
            child: SlideTransition(
              position: _animation3,
              child: CustomPaint(
                size: const Size(pieceSize, pieceSize),
                painter: PuzzlePiecePainter(
                  color: const Color(0xFFE5B30F),
                  rightBump: true,
                  topBump: true,
                ),
              ),
            ),
          ),

          /// ✅ Piece 4 — bottom right (white)
          Positioned(
            top: pieceSize,
            left: pieceSize,
            child: SlideTransition(
              position: _animation4,
              child: CustomPaint(
                size: const Size(pieceSize, pieceSize),
                painter: PuzzlePiecePainter(
                  color: Colors.white,
                  topBump: true,
                  leftBump: true,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PuzzlePiecePainter extends CustomPainter {
  final Color color;
  final bool topBump;
  final bool bottomBump;
  final bool leftBump;
  final bool rightBump;

  PuzzlePiecePainter({
    required this.color,
    this.topBump = false,
    this.bottomBump = false,
    this.leftBump = false,
    this.rightBump = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final double w = size.width;
    final double h = size.height;
    final double bumpSize = w * 0.2;
    final double bumpRadius = bumpSize;

    final path = Path();

    path.moveTo(0, 0);

    // ✅ Top edge
    if (topBump) {
      path.lineTo(w * 0.5 - bumpSize, 0);
      path.arcToPoint(
        Offset(w * 0.5 + bumpSize, 0),
        radius: Radius.circular(bumpRadius),
      );
    }
    path.lineTo(w, 0);

    // ✅ Right edge
    if (rightBump) {
      path.lineTo(w, h * 0.5 - bumpSize);
      path.arcToPoint(
        Offset(w, h * 0.5 + bumpSize),
        radius: Radius.circular(bumpRadius),
        clockwise: false,
      );
    }
    path.lineTo(w, h);

    // ✅ Bottom edge
    if (bottomBump) {
      path.lineTo(w * 0.5 + bumpSize, h);
      path.arcToPoint(
        Offset(w * 0.5 - bumpSize, h),
        radius: Radius.circular(bumpRadius),
        clockwise: false,
      );
    }
    path.lineTo(0, h);

    // ✅ Left edge
    if (leftBump) {
      path.lineTo(0, h * 0.5 + bumpSize);
      path.arcToPoint(
        Offset(0, h * 0.5 - bumpSize),
        radius: Radius.circular(bumpRadius),
      );
    }
    path.lineTo(0, 0);

    path.close();

    canvas.drawShadow(path, Colors.black26, 4, false);
    canvas.drawPath(path, paint);

    final borderPaint = Paint()
      ..color = Colors.grey.shade300
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/*
import 'package:construction_technect/app/core/utils/imports.dart';

class OnBoardingController extends GetxController {
  RxInt currentIndex = 0.obs;
  final PageController pageController = PageController();

  void nextPage() {
    if (currentIndex.value < 3) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      getStarted();
    }
  }

  void skip() {
    pageController.jumpToPage(3);
  }

  void getStarted() {
    Get.offAllNamed(Routes.LOGIN);
  }

  void onPageChanged(int index) {
    currentIndex.value = index;
  }
}
*/
