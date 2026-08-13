import "dart:developer";

import 'package:construction_technect/app/core/utils/app_validate.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/widgets/success_screen.dart';
import 'package:construction_technect/app/core/widgets/verifying_otp_screen.dart';
import 'package:construction_technect/app/modules/Authentication/forgotPassword/services/ForgotPasswordService.dart';
import 'package:construction_technect/app/modules/Authentication/forgotPassword/views/reset_password_view.dart';
import 'package:phone_number_hint/phone_number_hint.dart';
import 'package:timer_count_down/timer_controller.dart';

class ForgotPasswordController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final phoneEmailController = TextEditingController();
  final otpController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final RxString mobileValidationError = "".obs;
  final emailController = TextEditingController();
  RxString emailError = "".obs;
  RxBool isEmailValidating = false.obs;
  RxInt phonTap = 0.obs;
  final _phoneNumberHintPlugin = PhoneNumberHint();

  RxInt isValid = (-1).obs;
  RxString countryCode = "+91".obs;

  final countdownController = CountdownController(autoStart: true);
  RxBool isResendVisible = false.obs;
  final rememberMe = false.obs;

  void startTimer() {
    isResendVisible.value = false;
    countdownController.restart();
  }

  void onCountdownFinish() {
    isResendVisible.value = true;
  }

  final otpSend = false.obs;
  final otpVerify = false.obs;
  final isLoading = false.obs;
  final isNewPasswordVisible = false.obs;
  final isConfirmPasswordVisible = false.obs;
  FocusNode emailFocusNode = FocusNode();
  RxString resetTitle = "Forgot password".obs;

  final ForgotPasswordService forgotPasswordService = Get.find<ForgotPasswordService>();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null) {
      if (args['phone'] != null) {
        final String phone = args['phone'].toString();
        if (phone.startsWith('+')) {
          // Attempt to extract country code and number
          // For now, if it starts with +91, we set countryCode to +91 and take next 10 digits
          if (phone.startsWith('+91')) {
            countryCode.value = '+91';
            phoneEmailController.text = phone.substring(3).replaceAll(RegExp(r'\D'), '');
          } else {
            // General case: hope IntlPhoneField handles it or user adjusts
            phoneEmailController.text = phone.replaceAll(RegExp(r'\D'), '');
          }
        } else {
          phoneEmailController.text = phone.replaceAll(RegExp(r'\D'), '');
        }
      }
      if (args['email'] != null) {
        emailController.text = args['email'].toString();
      }
      if (args['countryCode'] != null) {
        countryCode.value = args['countryCode'].toString();
      }
    }
  }

  Future<void> validateEmailAvailability(String email) async {
    // First check format validation - if format is invalid, don't check API
    final formatError = Validate.validateEmail(email);
    if (formatError != null) {
      // Format error - clear API error, format error will be shown by validator
      emailError.value = "";
      isEmailValidating.value = false;
      return;
    }
  }

  void toggleNewPasswordVisibility() {
    isNewPasswordVisible.value = !isNewPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  Future<void> sendOtp() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    if (emailError.value.isNotEmpty) {
      SnackBars.errorSnackBar(content: emailError.value);
      return;
    }

    isLoading.value = true;
    otpController.text = "";
    try {
      final otpResponse = await forgotPasswordService.sendOtp(
        countryCode: countryCode.value,
        mobileNumber: phoneEmailController.text.trim(),
        email: emailController.text.trim(),
      );

      if (otpResponse.success == true) {
        otpSend.value = true;
        SnackBars.successSnackBar(content: 'OTP sent successfully');
      } else {
        otpSend.value = false;
        SnackBars.errorSnackBar(content: otpResponse.message ?? 'Failed to send OTP');
      }
    } catch (e) {
      otpSend.value = false;
      if (kDebugMode) {
        log(e.toString());
      }
    } finally {
      isLoading.value = false;
    }
  }

  // Mobile validation is now part of formKey.validate() in sendOtp

  // Verify OTP
  Future<void> verifyOtp() async {
    if (!_validateOtp()) return;

    isLoading.value = true;

    try {
      final otpResponse = await forgotPasswordService.verifyOtp(
        countryCode: countryCode.value,
        mobileNumber: phoneEmailController.text.trim(),
        otp: otpController.text.trim(),
      );

      if (otpResponse.success == true) {
        if (isLoading.value) {
          Get.to(
            () => VerifyingOtpScreen(
              header: "Verifying the OTP",
              onTap: () {
                otpVerify.value = true;
                SnackBars.successSnackBar(content: 'OTP verified successfully!');

                // Get.back(); // Close VerifyingOtpScreen
                Get.back(); // Close BottomSheet? Wait, no.

                Get.bottomSheet(ResetPasswordView(), isScrollControlled: true);
              },
            ),
          );
        }
      } else {
        SnackBars.errorSnackBar(content: otpResponse.message ?? 'OTP verification failed');
      }
    } catch (e) {
      // Error is already shown by ApiManager
    } finally {
      isLoading.value = false;
    }
  }

  // Future<void> getPhoneNumber() async {
  //   String? result;
  //   phonTap.value++;
  //   // Platform messages may fail, so we use a try/catch PlatformException.
  //   // We also handle the message potentially returning null.
  //   try {
  //     if (phonTap.value < 2) {
  //       result = await _phoneNumberHintPlugin.requestHint() ?? '';
  //       if (result.isNotEmpty) {
  //         phoneEmailController.text = result.substring(3);
  //       }
  //     }
  //   } on PlatformException {
  //     result = 'Failed to get hint.';
  //   }
  // }

  Future<void> getPhoneNumber() async {
    String? result;
    phonTap.value++;
    // Platform messages may fail, so we use a try/catch PlatformException.
    // We also handle the message potentially returning null.
    try {
      if (phonTap.value < 2) {
        result = await _phoneNumberHintPlugin.requestHint() ?? '';
        if (result.isNotEmpty) {
          // Robust parsing: strip all non-digits and take last 10 digits
          final String cleaned = result.replaceAll(RegExp(r'\D'), '');
          if (cleaned.length >= 10) {
            phoneEmailController.text = cleaned.substring(cleaned.length - 10);
          } else {
            phoneEmailController.text = cleaned;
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

  bool _validateOtp() {
    if (otpController.text.isEmpty) {
      SnackBars.errorSnackBar(content: 'Please enter OTP');
      return false;
    }

    if (otpController.text.length < 4) {
      SnackBars.errorSnackBar(content: 'Please enter 4 valid OTP');
      return false;
    }

    return true;
  }

  // Reset password
  Future<void> resetPassword() async {
    await _performPasswordReset();
  }

  Future<void> _performPasswordReset() async {
    isLoading.value = true;

    try {
      final resetResponse = await forgotPasswordService.resetPassword(
        countryCode: countryCode.value,
        mobileNumber: phoneEmailController.text.trim(),
        password: newPasswordController.text.trim(),
        confirmPassword: confirmPasswordController.text.trim(),
      );

      if (resetResponse.success == true) {
        myPref.saveCredentials(
          phoneEmailController.text.trim(),
          newPasswordController.text.trim(),
          remember: rememberMe.value,
        );
        Get.offAll(
          () => SuccessScreen(
            title: "Success!",
            image: Asset.forgetSImage,
            header: "Password is been Re-set \nPlease login using app with New Password",
            onTap: () {
              if (resetTitle.value == "Forgot Password" || resetTitle.value == "Forgot password") {
                Get.offAllNamed(Routes.ON_BOARDING);
              } else {
                if (myPref.role.val == "partner") {
                  Get.offAllNamed(Routes.PROFILE);
                } else {
                  Get.offAllNamed(Routes.CONNECTOR_PROFILE);
                }
              }
            },
          ),
        );
      } else {
        SnackBars.errorSnackBar(content: resetResponse.message ?? 'Password reset failed');
      }
    } catch (e) {
      if (kDebugMode) {
        log(e.toString());
      }
    } finally {
      isLoading.value = false;
    }
  }
}
