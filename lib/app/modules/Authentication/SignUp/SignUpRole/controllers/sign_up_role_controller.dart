import "dart:developer";

import 'package:construction_technect/app/core/utils/app_validate.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/SignUpService/sign_up_service.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/model/aadhar_details_model.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/model/gst_details_model.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/views/aadhar_verification_view.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/views/sign_up_more_details_view.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpPassword/views/sign_up_password_bottom_sheet.dart';
import 'package:timer_count_down/timer_controller.dart';

class SignUpRoleController extends GetxController {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final aadhaarController = TextEditingController();
  final gstController = TextEditingController();
  RxInt selectedRole = (-1).obs;
  TextEditingController otherRoleController = TextEditingController();
  RxString otherRoleString = "".obs;
  RxString selectedRoleName = "".obs;
  RxBool isVerified = false.obs;
  RxBool isGSTValid = false.obs;
  RxBool isGSTLoading = false.obs;
  Rx<DetailsGST> detailsGST = DetailsGST().obs;
  Rx<AadharDetailsModel> detailsAadhar = AadharDetailsModel().obs;
  RxBool isAadharVerified = false.obs;
  String? currentRoute;
  final otpController = TextEditingController();
  final otpSend = false.obs;
  final otpVerify = false.obs;
  RxBool isResendVisible = false.obs;
  final countdownController = CountdownController(autoStart: true);
  RxBool showRoleDetails = false.obs;

  final MainSignUpService _signUpService = Get.find<MainSignUpService>();

  void skipNow() {
    // Generate dummy token
    final String dummyToken = "guest_token_${DateTime.now().millisecondsSinceEpoch}";
    myPref.setToken(dummyToken);

    // Set default role if none selected (default to connector for guests)
    if (selectedFinalRole.value.isEmpty) {
      selectedFinalRole.value = "connector";
      myPref.setRole("connector");
    }

    // Mark as guest in CommonController
    if (Get.isRegistered<CommonController>()) {
      Get.find<CommonController>().isGuestMode.value = true;
    }

    // Navigate to Home based on role
    // if (selectedFinalRole.value == "partner") {
    //   Get.offAllNamed(Routes.MAIN);
    // } else {
      Get.offAllNamed(Routes.MAIN);
    // }
  }

  void startTimer() {
    isResendVisible.value = false;
    countdownController.restart();
  }

  void onCountdownFinish() {
    isResendVisible.value = true;
  }

  Future<bool> sendOTPAadhar() async {
    try {
      final otpResponse = await _signUpService.sendAadharOTP(
        aadharNumber: aadhaarController.text.trim(),
      );
      if (otpResponse.success == true) {
        SnackBars.successSnackBar(content: 'OTP sent successfully to your Aadhar Mobile Number');
        otpSend.value = true;
        return true;
      } else {
        SnackBars.errorSnackBar(content: otpResponse.message ?? 'Failed to send OTP');
        otpSend.value = false;
        return false;
      }
    } catch (e) {
      print(e);
      //SnackBars.errorSnackBar(content: 'Error sending OTP: $e');
      otpSend.value = false;
      return false;
    }
  }

  void openSignUpBottomSheet() {
    Get.bottomSheet(
      SignUpMoreDetailsBottomSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  Future<void> verifyAadharOTP() async {
    try {
      final otp = otpController.text.trim();

      if (otp.isEmpty) {
        SnackBars.errorSnackBar(content: "Please enter OTP");
        return;
      }

      if (otpSend.value != true) {
        SnackBars.errorSnackBar(content: "Please send OTP first");
        return;
      }

      final response = await _signUpService.veriAadharOTP(otp: otp);

      if (response.success == true) {
        log('Aadhar Verified Successfully');

        detailsAadhar.value = response;
        isGSTValid.value = true;
        isAadharVerified.value = true;
        otpVerify.value = true;

        myPref.setAadhar(aadhaarController.text.trim());
        myPref.setKYC(true);

        SnackBars.successSnackBar(content: "Aadhaar verified successfully");

        // OTP sheet band
        if (Get.isBottomSheetOpen == true) {
          Get.back();
        }

        // Next → password sheet (role sheet stack me rahegi)
        Get.bottomSheet(
          SetPasswordBottomSheet(), // import check karo
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
        );
      } else {
        isGSTValid.value = false;
        otpVerify.value = false;
        SnackBars.errorSnackBar(
          content: response.message ?? "Invalid OTP, please try again",
        );
      }
    } catch (e) {
      log("verifyAadharOTP error: $e");
      isGSTValid.value = false;
      otpVerify.value = false;
      SnackBars.errorSnackBar(content: "Error verifying OTP");
    }
  }

  void showBottomSheet() {
    Get.bottomSheet(
      const AadharOtpVerificationView(),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    );
  }

  Future<void> validateGSTAvailability() async {
    final value = gstController.text.trim();
    isVerified.value = await Validate.validateGSTAvailability(value);
  }

  @override
  void onInit() {
    super.onInit();
    firstNameController.text = myPref.getFirstName();
    lastNameController.text = myPref.getLastName();
  }

  RxString selectedFinalRole = "".obs;

  Future<void> verifyGSTDetails() async {
    final response = await _signUpService.verifyGST(gstNumber: gstController.text.trim());
    if (response.success == true) {
      SnackBars.successSnackBar(content: 'GST verified successfully!');
      isGSTValid.value = true;

      myPref.setKYC(true);
      detailsGST.value = response;
      myPref.setGst(gstController.text.trim());
    }
  }

  List roleName = [
    'Manufacturer',
    'House-Owner',
    'Architect',
    'Designer/ Engineer',
    'Contractor',
    'Other',
  ];

  List roleId = [1, 2, 3, 4, 5, 6];

  final roleImages = [
    Asset.role1,
    Asset.houseOwner,
    Asset.architect,
    Asset.design,
    Asset.contractor,
    Asset.other,
  ];

  void selectRole(int index) {
    selectedRole.value = index;
  }
}
