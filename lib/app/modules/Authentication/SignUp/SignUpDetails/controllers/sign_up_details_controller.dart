import 'dart:developer';

import 'package:construction_technect/app/core/utils/app_validate.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
// success_screen and verifying_otp_screen no longer used in this flow
//import 'package:construction_technect/app/core/widgets/success_screen.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/SignUpService/SignUpService.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/SignUpService/sign_up_service.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/views/otp%20status/OtpStatusScreen.dart';
//import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/views/sign_up_details_view.dart';
//import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/views/otp_verification_screen.dart';
//import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/model/UserDataModel.dart';
//import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpRole/controllers/sign_up_role_controller.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpRole/views/sign_up_role_bottom_sheet.dart';
import 'package:phone_number_hint/phone_number_hint.dart';
import 'package:timer_count_down/timer_controller.dart';

class SignUpDetailsController extends GetxController {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final mobileNumberController = TextEditingController();
  final emailController = TextEditingController();
  final otpController = TextEditingController();
  final gstController = TextEditingController();
  final aadhaarController = TextEditingController();
  final designationController = TextEditingController();


  final List<String> designationOptions = [
    'manufacturer',
    'Architect',
    'designer',
    'Company',
    'Contractors',
    'Civil engineer',
    'House owner',
    'Others',
  ];
  RxnString selectedDesignation = RxnString();
  SignUpService signUpService = SignUpService();
  final MainSignUpService _mainSignUpService = Get.find<MainSignUpService>();
  final otpSend = false.obs;
   final otpVerify = false.obs;
   RxString otpError = "".obs;
   RxBool isVerified = false.obs;
  FocusNode emailFocusNode = FocusNode();

  RxInt isValid = (-1).obs;
  RxString countryCode = "+91".obs;
  RxString numberError = "".obs;
  RxInt phonTap = 0.obs;
  final _phoneNumberHintPlugin = PhoneNumberHint();

  // final RxString mobileValidationError = "".obs;

  Future<void> getPhoneNumber() async {
    String? result;
    phonTap.value++;
    // Platform messages may fail, so we use a try/catch PlatformException.
    // We also handle the message potentially returning null.
    try {
      if (phonTap.value < 2) {
        result = await _phoneNumberHintPlugin.requestHint() ?? '';
        if (result.isNotEmpty) {
          // Strip all non-digits
          final String cleaned = result.replaceAll(RegExp(r'\D'), '');
          // If it has more than 10 digits, it likely includes country code, take last 10
          if (cleaned.length > 10) {
            mobileNumberController.text = cleaned.substring(cleaned.length - 10);
          } else {
            mobileNumberController.text = cleaned;
          }
        }
      }
    } on PlatformException {
      result = 'Failed to get hint.';
    }

    // If the widget was removed from the tree while the asynchronous platform
    // message was in flight, we want to discard the reply rather than calling
    // setState to update our non-existent appearance.
  }

  final countdownController = CountdownController(autoStart: true);
  RxBool isResendVisible = false.obs;
  RxBool isLoading = false.obs;
  RxBool isOTPLoading = false.obs;

  // Step management
  RxInt currentStep = 1.obs;

  // Email validation state
  RxString emailError = "".obs;
  RxBool isEmailValidating = false.obs;

  void nextStep() {
    if (currentStep.value < 2) {
      currentStep.value++;
    }
  }

  void previousStep() {
    if (currentStep.value > 1) {
      currentStep.value--;
    }
  }

  @override
  void onInit() {
    super.onInit();
    log("Init called again");
    currentStep.value = 1;
    firstNameController.clear();
    lastNameController.clear();
    mobileNumberController.text = "";
    emailController.text = "";
    designationController.clear();
    selectedDesignation.value = null;
    emailError.value = "";
    numberError.value = "";
    otpController.addListener(() {
      if (otpError.value.isNotEmpty) {
        otpError.value = "";
      }
    });
  }

  void startTimer() {
    isResendVisible.value = false;
    countdownController.restart();
  }

  void onCountdownFinish() {
    isResendVisible.value = true;
  }

  Future<void> validateGSTAvailability() async {
    final value = gstController.text.trim();
    isVerified.value = await Validate.validateGSTAvailability(value);
  }

  Future<void> validateEmailAvailability(String email) async {
    final formatError = Validate.validateEmail(email);
    if (formatError != null) {
      emailError.value = formatError;
      isEmailValidating.value = false;
      return;
    }

    isEmailValidating.value = true;
    final apiError = await Validate.validateEmailAsync(email);
    emailError.value = apiError ?? "";
    isEmailValidating.value = false;
  }

  Future<String?> validateNumberAvailability(String number) async {
    final error = await Validate.validateMobileNumberAsync(number, countryCode: countryCode.value);
    if (error != null && error.isNotEmpty) {
      numberError.value = error;
      isValid.value = 1;
    } else {
      numberError.value = "";
      isValid.value = -1;
    }
    return error;
  }

  Future<bool> verifyMobileNumber() async {
    try {
      // First check if mobile number is available
      final availabilityError = await validateNumberAvailability(mobileNumberController.text);

      // If number is not available, return error message
      // Empty string means valid, null also means valid (shouldn't happen with async)
      if (availabilityError != null && availabilityError.isNotEmpty) {
        numberError.value = availabilityError;
        return false;
      }

      // Send OTP if mobile number is available
      if (!otpSend.value) {
        final otpResponse = await signUpService.sendOtp(
          mobileNumber: mobileNumberController.text,
          email: emailController.text,
        );

        if (otpResponse.success == true) {
          SnackBars.successSnackBar(
            content: 'OTP sent successfully to ${mobileNumberController.text}',
          );
          otpSend.value = true;
          return true;
        } else {
          SnackBars.errorSnackBar(content: otpResponse.message ?? 'Failed to send OTP');
          return false;
        }
      } else {
        await sendOtp();
        return true;
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: 'Error sending OTP');
      log("verifyMobileNumber: $e");
      return false;
    }
  }

  // Resend OTP method
  Future<void> sendOtp() async {
    try {
      final otpResponse = await signUpService.resendOtp(
        mobileNumber: mobileNumberController.text,
        code: countryCode.value,
        email: emailController.text,
      );

      if (otpResponse.success == true) {
        SnackBars.successSnackBar(
          content: 'OTP resent successfully to ${mobileNumberController.text}',
        );
      } else {
        SnackBars.errorSnackBar(content: otpResponse.message ?? 'Failed to resend OTP');
        otpSend.value = false;
      }
      startTimer();
    } catch (e) {
      otpSend.value = false;
    }
  }

  void resetOtpState() {
    try {
      otpSend.value = false;
      otpVerify.value = false;
      isResendVisible.value = false;
      otpController.text = '';
      // Safely stop/reset countdown if supported
      try {
        countdownController.restart();
      } catch (_) {}
    } catch (_) {}
  }

  Future<void> proceedToPassword() async {
    await verifyOtp();
  }

  // Verify OTP method

  Future<void> verifyOtp() async {
    try {
      isOTPLoading.value = true;

      final otpResponse = await _mainSignUpService.verifyOtp(
        mobileNumber: mobileNumberController.text,
        otp: otpController.text,
        countryCode: countryCode.value,
      );

      log("OTP response = $otpResponse");

      if (otpResponse.success == true &&
          otpResponse.user?.phoneVerified == true) {

        otpError.value = "";

        otpVerify.value = true;
        myPref.setToken(otpResponse.token!);
        myPref.setTokenType(otpResponse.tokenType!);
        myPref.setPhone(mobileNumberController.text.trim());
        myPref.setEmail(emailController.text.trim());
        myPref.setCC(countryCode.value);

        Get.off(() => const OtpStatusScreen(isSuccess: true));

      } else {

        otpError.value =
            otpResponse.message ?? "Wrong OTP. Please re-enter.";

        Get.off(() => const OtpStatusScreen(isSuccess: false));
      }

    } catch (e) {

      if (kDebugMode) {
        log(e.toString());
      }

      final error = e.toString();

      if (error.contains("Invalid OTP")) {
        otpError.value = "Wrong OTP. Please re-enter.";
      } else {
        otpError.value = "Something went wrong. Please try again.";
      }

      return;

    } finally {
      isOTPLoading.value = false;
    }
  }

  // ----------------------------------------------------------------------



  // Future<void> verifyOtp() async {
  //   try {
  //     isOTPLoading.value = true;
  //
  //     final otpResponse = await _mainSignUpService.verifyOtp(
  //       mobileNumber: mobileNumberController.text,
  //       otp: otpController.text,
  //       countryCode: countryCode.value,
  //     );
  //
  //     log("OTP response = $otpResponse");
  //
  //     if (otpResponse.success == true) {
  //       otpError.value = ""; // Clear on success
  //       if (isOTPLoading.value) {
  //         if (otpResponse.user?.phoneVerified == true) {
  //           log("Token Verification");
  //           log("Token ${otpResponse.token}");
  //           otpVerify.value = true;
  //           myPref.setToken(otpResponse.token!);
  //           myPref.setTokenType(otpResponse.tokenType!);
  //           myPref.setPhone(mobileNumberController.text.trim());
  //           myPref.setEmail(emailController.text.trim());
  //           myPref.setCC(countryCode.value);
  //           SnackBars.successSnackBar(content: 'OTP verified successfully!');
  //           Get.off(() => const OtpStatusScreen(isSuccess: true,));
  //
  //           // Navigate to the OnBoarding screen as background so the role
  //           // bottom sheet appears on top of the same onboarding UI.
  //
  //           // Get.offAllNamed(Routes.ON_BOARDING);
  //           // await Future.delayed(const Duration(milliseconds: 300));
  //           // Get.bottomSheet(
  //           //   SignUpRoleBottomSheet(),
  //           //   isScrollControlled: true,
  //           //   backgroundColor: Colors.transparent,
  //           // );
  //
  //         } else {
  //           otpError.value = 'OTP verification failed. Please try again.';
  //           SnackBars.errorSnackBar(content: 'OTP verification failed. Please try again.');
  //         }
  //       }
  //     } else {
  //       Get.off(() => const OtpStatusScreen(isSuccess: false));
  //       otpError.value = otpResponse.message ?? 'Failed to verify OTP';
  //       SnackBars.errorSnackBar(content: otpResponse.message ?? 'Failed to verify OTP');
  //     }
  //   } catch (e) {
  //     otpError.value = "An unexpected error occurred: $e";
  //     if (kDebugMode) {
  //       log(e.toString());
  //     }
  //   } finally {
  //     isOTPLoading.value = false;
  //   }
  // }


}
