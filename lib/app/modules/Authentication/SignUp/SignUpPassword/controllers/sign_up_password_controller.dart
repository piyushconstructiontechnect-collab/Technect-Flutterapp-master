import "dart:developer";

// import 'package:construction_technect/app/core/utils/imports.dart';
// import 'package:construction_technect/app/core/widgets/success_screen.dart';
// import 'package:construction_technect/app/modules/SignUpDetails/SignUpService/SignUpService.dart';
// import 'package:construction_technect/app/modules/SignUpDetails/model/UserDataModel.dart';

// class SignUpPasswordController extends GetxController {
//   final passwordController = TextEditingController();
//   final confirmPasswordController = TextEditingController();

//   final password = ''.obs;
//   final confirmPassword = ''.obs;
//   final isPasswordVisible = false.obs;
//   final isConfirmPasswordVisible = false.obs;

//   SignUpService signUpService = SignUpService();
//   final isLoading = false.obs;

//   UserDataModel? userData;

//   @override
//   void onInit() {
//     super.onInit();

//     // Get user data passed from previous screen
//     final arguments = Get.arguments;
//     if (arguments != null && arguments is UserDataModel) {
//       userData = arguments;
//     }

//     passwordController.addListener(() {
//       password.value = passwordController.text;
//     });
//     confirmPasswordController.addListener(() {
//       confirmPassword.value = confirmPasswordController.text;
//     });
//   }

//   void togglePasswordVisibility() {
//     isPasswordVisible.value = !isPasswordVisible.value;
//   }

//   void toggleConfirmPasswordVisibility() {
//     isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
//   }

//   @override
//   void onClose() {
//     passwordController.dispose();
//     confirmPasswordController.dispose();
//     super.onClose();
//   }

//   bool isFormValid() {
//     return password.value.isNotEmpty &&
//         confirmPassword.value.isNotEmpty &&
//         password.value == confirmPassword.value &&
//         password.value.length >= 8;
//   }

//   Future<void> completeSignUp() async {
//     if (!isFormValid()) {
//       if (password.value.isEmpty || confirmPassword.value.isEmpty) {
//         SnackBars.errorSnackBar(content: 'Please fill all required fields');
//       } else if (password.value != confirmPassword.value) {
//         SnackBars.errorSnackBar(content: 'Passwords do not match');
//       } else if (password.value.length < 8) {
//         SnackBars.errorSnackBar(content: 'Password must be at least 8 characters long');
//       }
//       return;
//     }

//     isLoading.value = true;

//     try {
//       // Check if user data is available
//       if (userData == null) {
//         SnackBars.errorSnackBar(content: 'User data not found. Please try again.');
//         return;
//       }

//       final signUpResponse = await signUpService.signup(
//         roleName: userData!.roleName,
//         firstName: userData!.firstName,
//         lastName: userData!.lastName,
//         countryCode: userData!.countryCode,
//         mobileNumber: userData!.mobileNumber,
//         email: userData!.email,
//         password: password.value,
//         gst: userData!.gst,
//         confirmPassword: confirmPassword.value,
//       );

//       if (signUpResponse.success == true) {
//         Get.to(
//               () => SuccessScreen(
//             title: "Success!",
//             header: "Account created successfully !",
//             image: Asset.forgetSImage,
//             onTap: () {
//               Get.offAllNamed(Routes.ADD_LOCATION_MANUALLY);
//             },
//           ),
//         );
//       } else {
//         SnackBars.errorSnackBar(
//           content: signUpResponse.message ?? 'Failed to create account',
//         );
//       }
//     } catch (e) {
//       // Error snackbar is already shown by ApiManager
//     } finally {
//       isLoading.value = false;
//     }
//   }

// }

import 'package:construction_technect/app/core/services/app_service.dart';
import 'package:construction_technect/app/core/services/fcm_service.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/widgets/success_screen.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/SignUpService/SignUpService.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/SignUpService/sign_up_service.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/model/UserDataModel.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/model/complete_signup_model.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class SignUpPasswordController extends GetxController {
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final houseNoController = TextEditingController();
  final buildingBlockController = TextEditingController();
  final landmarkAreaController = TextEditingController();
  final pincodeController = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final countryController = TextEditingController();
  final othersLabelController = TextEditingController();
  final searchController = TextEditingController();

  final isPasswordVisible = false.obs;
  final isConfirmPasswordVisible = false.obs;
  final rememberMe = false.obs;

  RxString selectedLabel = 'home'.obs;
  final List<String> labelOptions = ['home', 'Project', 'Office', 'Billing', 'other'];

  RxBool isAddressLoading = false.obs;
  RxString selectedAddress = ''.obs;
  late GoogleMapController mapController;
  RxDouble mapZoom = 16.0.obs;
  RxBool isSearching = false.obs;

  final MainSignUpService _mainSignUpService = Get.find<MainSignUpService>();
  final AppHiveService _appHiveService = Get.find<AppHiveService>();

  SignUpService signUpService = SignUpService();
  final isLoading = false.obs;

  UserDataModel? userData;
  String? firstName;
  String? lastName;
  String? role;
  String? phone;
  String? email;
  String? cc;
  String? designation;
  String? gst;
  String? aadhar;
  Rx<LatLng> currentPosition = const LatLng(21.1702, 72.8311).obs;

  @override
  void onInit() {
    super.onInit();
    final arguments = Get.arguments;
    if (arguments != null && arguments is Map) {
      firstName = arguments['firstName'] ?? myPref.getFirstName();
      lastName = arguments['lastName'] ?? myPref.getLastName();
    } else {
      firstName = myPref.getFirstName();
      lastName = myPref.getLastName();
    }
    phone = myPref.getPhone();
    email = myPref.getEmail();
    role = myPref.getRole();
    cc = myPref.getCC();
    designation = myPref.getDesignation();
    gst = myPref.getGst();
    aadhar = myPref.getAadhar();
    getCurrentLocation();
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  @override
  void onClose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    houseNoController.dispose();
    buildingBlockController.dispose();
    landmarkAreaController.dispose();
    pincodeController.dispose();
    cityController.dispose();
    stateController.dispose();
    countryController.dispose();
    othersLabelController.dispose();
    searchController.dispose();
    super.onClose();
  }

  Future<void> getCurrentLocation() async {
    try {
      //isLoading.value = true;

      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        SnackBars.errorSnackBar(
          content: 'Location services are disabled. Please enable location services.',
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
        SnackBars.errorSnackBar(content: 'Location permissions are permanently denied.');
        return;
      }

      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );

      currentPosition.value = LatLng(position.latitude, position.longitude);
      _getAddressFromCoordinates(position.latitude, position.longitude);
      try {
        mapController.animateCamera(CameraUpdate.newLatLngZoom(currentPosition.value, 16.0));
      } catch (e) {
        // Map controller might not be initialized yet
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: 'Error getting current location: $e');
    }
  }

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
    // Move to current position once map is created
    mapController.animateCamera(CameraUpdate.newLatLngZoom(currentPosition.value, 16.0));
  }

  void onCameraMove(CameraPosition position) {
    currentPosition.value = position.target;
  }

  void onCameraIdle() {
    if (isSearching.value == false) {
      _getAddressFromCoordinates(currentPosition.value.latitude, currentPosition.value.longitude);
    } else {
      isSearching.value = false;
    }
  }

  Future<void> _getAddressFromCoordinates(double lat, double lng) async {
    try {
      isAddressLoading.value = true;
      final List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final Placemark place = placemarks[0];

        // Auto-fill fields
        pincodeController.text = place.postalCode ?? '';
        cityController.text = place.locality ?? place.subAdministrativeArea ?? '';
        stateController.text = place.administrativeArea ?? '';
        countryController.text = place.country ?? '';
        landmarkAreaController.text = place.subLocality ?? '';

        final String address = [
          place.street,
          place.subLocality,
          place.locality,
          place.administrativeArea,
          place.postalCode,
          place.country,
        ].where((e) => e != null && e.isNotEmpty).join(', ');

        selectedAddress.value = address;
        searchController.text = address;
      }
    } catch (e) {
      selectedAddress.value = 'Address not found';
    } finally {
      isAddressLoading.value = false;
    }
  }

  bool validateAddress() {
    if (houseNoController.text.trim().isEmpty) {
      SnackBars.errorSnackBar(content: 'Please enter House no. and floor');
      return false;
    }
    if (pincodeController.text.trim().isEmpty) {
      SnackBars.errorSnackBar(content: 'Please enter Pincode');
      return false;
    }
    if (selectedLabel.value == 'other' && othersLabelController.text.trim().isEmpty) {
      SnackBars.errorSnackBar(content: 'Please enter a name for your location');
      return false;
    }
    return true;
  }

  Future<void> signUpComplete() async {
    // Fetch designation from basic info controller designation if exists or other designation
    isLoading.value = true;

    try {
      final fcmToken = await FCMService.getFCMToken();
      final deviceType = FCMService.getDeviceType();
      final currentRole = role ?? myPref.getRole();
      final currentPhone = phone ?? myPref.getPhone();

      log("YEs Done ${currentPosition.value}");
      log(
        "👤 signUpComplete → firstName: '${myPref.getFirstName()}', lastName: '${myPref.getLastName()}', designation: '${myPref.getDesignation()}', role: '${myPref.getRole()}'",
      );
      final response = await _mainSignUpService.completeSignUp(
        roleName: (role?.isNotEmpty == true ? role! : myPref.getRole()) == "connector"
            ? "connector"
            : "merchant",
        firstName: myPref.getFirstName().isNotEmpty ? myPref.getFirstName() : (firstName ?? ''),
        lastName: myPref.getLastName().isNotEmpty ? myPref.getLastName() : (lastName ?? ''),
        password: passwordController.text.trim(),
        confirmPassword: confirmPasswordController.text.trim(),
        fcmToken: fcmToken,
        deviceType: deviceType,
        designation: myPref.getDesignation().isNotEmpty
            ? myPref.getDesignation()
            : (designation ?? ''),
        address: {
          "label": selectedLabel.value == 'other'
              ? othersLabelController.text.trim()
              : selectedLabel.value,
          "addressLine1": houseNoController.text.trim(),
          "addressLine2": [
            buildingBlockController.text.trim(),
            landmarkAreaController.text.trim(),
          ].where((element) => element.isNotEmpty).join(", "),
          "city": cityController.text.trim(),
          "state": stateController.text.trim(),
          "pincode": pincodeController.text.trim(),
          "country": countryController.text.trim(),
          "latitude": currentPosition.value.latitude,
          "longitude": currentPosition.value.longitude,
        },
        deviceInfo: deviceType,
        referralCode: "",
      );
      log("NotDone");
      if (response.success == true) {
        SnackBars.successSnackBar(content: "Password set Successfully");
        if (response.token != null) {
          await _appHiveService.setToken(response.token!);
          await _appHiveService.setTokenType(response.tokenType!);
          myPref.setToken(response.token!);
          myPref.setTokenType(response.tokenType!);
        }
        if (response.user != null) {
          await _appHiveService.setUser(response.user ?? UserMainModel());
          myPref.setUserModel(response.user ?? UserMainModel());
          log("LAst ${response.user?.firstName}");
        }
        //if (response.user != null) {

        //}

        myPref.saveCredentials(
          currentPhone,
          passwordController.text.trim(),
          remember: rememberMe.value,
        );

        Get.to(
          () => SuccessScreen(
            title: "Success!",
            header: "Sign up Successfull",
            image: Asset.forgetSImage,
            onTap: () {
              log("Done signup as $currentRole");
              if (currentRole == "connector") {
                Get.offAllNamed(Routes.CONNECTOR_ADD_PROJECT, arguments: {'fromSignup': true});
              } else {
                Get.offAllNamed(Routes.ON_BOARDING);
              }
            },
          ),
        );
        SnackBars.errorSnackBar(content: response.message ?? 'Failed to create account');
      }
    } catch (e) {
      log(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /* Future<void> completeSignUp() async {
    isLoading.value = true;

    try {
      if (userData == null) {
        SnackBars.errorSnackBar(
          content: 'User data not found. Please try again.',
        );
        return;
      }

      // Get FCM token and device type
      final fcmToken = await FCMService.getFCMToken();
      final deviceType = FCMService.getDeviceType();

      final signUpResponse = await signUpService.signup(
        roleName: userData!.roleName,
        firstName: userData!.firstName,
        lastName: userData!.lastName,
        marketPlaceRole: userData!.marketPlaceRole,
        countryCode: userData!.countryCode,
        mobileNumber: userData!.mobileNumber,
        email: userData!.email,
        password: passwordController.text,
        gst: userData!.gst,
        confirmPassword: confirmPasswordController.text,
        address: userData!.address,
        aadhaar: userData!.aadhaar,
        panCard: userData!.panCard,
        fcmToken: fcmToken,
        deviceType: deviceType,
      );

      if (signUpResponse.success == true) {
        SnackBars.successSnackBar(content: "Password set Successfully");
        if (signUpResponse.data?.token != null) {
          myPref.setToken(signUpResponse.data!.token!);
        }
        if (signUpResponse.data?.user != null) {
          myPref.setUserModel(signUpResponse.data!.user!);
        }

        if (rememberMe.value) {
          myPref.saveCredentials(
            userData!.mobileNumber,
            passwordController.text,
          );
        } else {
          myPref.clearCredentials();
        }

        Get.to(
          () => SuccessScreen(
            title: "Success!",
            header: "New password set",
            image: Asset.forgetSImage,
            onTap: () {
              Get.find<CommonController>().fetchProfileData();
              Get.find<CommonController>().loadTeamFromStorage();
              Get.offAllNamed(Routes.MAIN);
            },
          ),
        );
      } else {
        SnackBars.errorSnackBar(
          content: signUpResponse.message ?? 'Failed to create account',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        log(e.toString());
      }
    } finally {
      isLoading.value = false;
    }
  } */
}
