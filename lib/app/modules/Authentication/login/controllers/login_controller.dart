import 'dart:developer';

import 'package:construction_technect/app/core/services/app_service.dart';
import 'package:construction_technect/app/core/services/fcm_service.dart';
import 'package:construction_technect/app/core/utils/app_validate.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/widgets/commom_phone_field.dart';
import 'package:construction_technect/app/core/widgets/google_sign_in_service.dart';
import 'package:construction_technect/app/core/widgets/success_screen.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/SignUpService/SignUpService.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/model/complete_signup_model.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/views/sign_up_details_view.dart';
import 'package:construction_technect/app/modules/Authentication/forgotPassword/views/otp_verification_view.dart';
import 'package:construction_technect/app/modules/Authentication/login/models/LoginModel.dart';
import 'package:construction_technect/app/modules/Authentication/login/services/LoginService.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/controller/connector_home_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/services/HomeService.dart';
import 'package:phone_number_hint/phone_number_hint.dart';
import 'package:timer_count_down/timer_controller.dart';

class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final mobileController = TextEditingController();
  final passwordController = TextEditingController();

  final AppHiveService _appHiveService = Get.find<AppHiveService>();

  FocusNode mobileFocusNode = FocusNode();
  FocusNode passwordFocusNode = FocusNode();
  final rememberMe = false.obs;
  final RxString loginError = "".obs;

  //RxString _result = 'Unknown'.obs;
  final RxString mobileValidationError = "".obs;
  RxInt isValid = (-1).obs;
  RxString countryCode = "+91".obs;
  HomeService homeService = HomeService();
  final _phoneNumberHintPlugin = PhoneNumberHint();
  final LoginService loginService = Get.find<LoginService>();
  final isLoading = false.obs;
  final isPasswordVisible = false.obs;
  RxInt phonTap = 0.obs;

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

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
            mobileController.text = cleaned.substring(cleaned.length - 10);
          } else {
            mobileController.text = cleaned;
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

  @override
  void onInit() {
    super.onInit();
    if (myPref.isRememberMeEnabled()) {
      final savedMobile = myPref.getSavedMobileNumber();
      final savedPassword = myPref.getSavedPassword();

      if (savedMobile.isNotEmpty && savedPassword.isNotEmpty) {
        mobileController.text = savedMobile;
        passwordController.text = savedPassword;
        rememberMe.value = true;
      }
    }

    // Clear error when user starts typing
    mobileController.addListener(() {
      if (loginError.value.isNotEmpty) {
        loginError.value = "";
      }
      if (mobileValidationError.value.isNotEmpty) {
        mobileValidationError.value = "";
        isValid.value = -1;
      }
    });

    passwordController.addListener(() {
      if (loginError.value.isNotEmpty) {
        loginError.value = "";
      }
    });
  }

  @override
  void onClose() {
    //mobileController.dispose();
    //passwordController.dispose();
    //mobileFocusNode.dispose();
    //passwordFocusNode.dispose();
    super.onClose();
  }

  Future<void> login() async {
    isLoading.value = true;
    loginError.value = ""; //
    log("Login Started");

    try {
      // Get FCM token and device type
      final fcmToken = await FCMService.getFCMToken();
      final deviceType = FCMService.getDeviceType();
      log("Login Done Started1234");
      final loginResponse = await loginService.login(
        countryCode: countryCode.value,
        mobileNumber: mobileController.text,
        password: passwordController.text,
        fcmToken: fcmToken,
        deviceType: deviceType,
      );
      log("Login Done Started123456");
      if (loginResponse.success == true) {
        // print all data here
        log("message ${loginResponse.message}");
        log("token ${loginResponse.token}");
        log("tokenType ${loginResponse.tokenType}");
        log("user ${loginResponse.user}");
        log("success ${loginResponse.success}");

        myPref.setIsTeamLogin(false);
        loginError.value = "";
        if (loginResponse.token != null) {
          await _appHiveService.setToken(loginResponse.token!);
          myPref.setToken(loginResponse.token ?? '');
        }
        if (loginResponse.tokenType != null) {
          await _appHiveService.setTokenType(loginResponse.tokenType!);
          myPref.setTokenType(loginResponse.tokenType ?? '');
        }

        if (loginResponse.user != null) {
          await _appHiveService.setUser(loginResponse.user ?? UserMainModel());
          myPref.setUserModel(loginResponse.user ?? UserMainModel());
          log("LAst ${loginResponse.user?.firstName}");
        }

        if ((loginResponse.user?.lastActiveProfileType ?? "").toLowerCase() == "merchant") {
          myPref.setRole("partner");
        } else {
          myPref.setRole("connector");
        }
        myPref.saveCredentials(
          mobileController.text.trim(),
          passwordController.text.trim(),
          remember: rememberMe.value,
        );
        Get.offAll(
          () => SuccessScreen(
            title: "Success!",
            header: "Log in Successful",
            onTap: () async {
              if (Get.isBottomSheetOpen == true) {
                Get.back();
              }

              await Get.find<CommonController>().refreshProfile();
              await Get.find<ConnectorHomeController>().getConnectorModuleData();
              await Get.find<CommonController>().loadTeamFromStorage();
              await Future.delayed(const Duration(milliseconds: 100));
              Get.offAllNamed(Routes.MAIN);
            },
          ),
        );
      } else {
        loginError.value = loginResponse.message ?? 'Invalid mobile number or password';
      }
    } catch (e) {
      loginError.value = "Invalid mobile number or password";
      log("Login NOt done123");
    } finally {
      isLoading.value = false;
      log("Login NOt done");
    }
  }

  void showBottomSheet() {
    Get.bottomSheet(
      const SignUpDetailsView(),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    ).whenComplete(() {
      FocusManager.instance.primaryFocus?.unfocus();
    });
  }

  Future<void> loginWithGoogle() async {
    isLoading.value = true;
    loginError.value = "";

    try {
      final String? idToken = await GoogleSignInService.getIdToken();
      if (idToken == null) {
        isLoading.value = false;
        return; // User cancelled
      }

      final fcmToken = await FCMService.getFCMToken();
      final deviceType = FCMService.getDeviceType();

      final loginResponse = await loginService.googleOAuthLogin(
        idToken: idToken,
        fcmToken: fcmToken,
        deviceType: deviceType,
      );

      if (loginResponse.success == true) {
        log("Google login success");
        myPref.setIsTeamLogin(false);
        loginError.value = "";

        if (loginResponse.token != null) {
          await _appHiveService.setToken(loginResponse.token!);
          myPref.setToken(loginResponse.token ?? '');
        }
        if (loginResponse.tokenType != null) {
          await _appHiveService.setTokenType(loginResponse.tokenType!);
          myPref.setTokenType(loginResponse.tokenType ?? '');
        }

        if (loginResponse.user != null) {
          await _appHiveService.setUser(loginResponse.user ?? UserMainModel());
          myPref.setUserModel(loginResponse.user ?? UserMainModel());
        }

        if ((loginResponse.user?.lastActiveProfileType ?? "").toLowerCase() == "merchant") {
          myPref.setRole("partner");
        } else {
          myPref.setRole("connector");
        }

        Get.offAll(
          () => SuccessScreen(
            title: "Success!",
            header: "Log in Successful",
            onTap: () async {
              if (Get.isBottomSheetOpen == true) {
                Get.back();
              }
              await Get.find<CommonController>().refreshProfile();
              await Get.find<ConnectorHomeController>().getConnectorModuleData();
              await Get.find<CommonController>().loadTeamFromStorage();
              Get.offAllNamed(Routes.MAIN);
            },
          ),
        );
      } else {
        loginError.value = loginResponse.message ?? 'Google Sign-In failed';
        SnackBars.errorSnackBar(content: loginError.value);
      }
    } catch (e) {
      log("Google Login error: $e");
      loginError.value = "Google Sign-In failed. Please try again.";
      SnackBars.errorSnackBar(content: loginError.value);
    } finally {
      isLoading.value = false;
    }
  }

  /* Future<void> callSocialLoginAPI(User user) async {
        } else {
          myPref.clearCredentials();
        }
        Get.offAll(
          () => SuccessScreen(
            title: "Success!",
            header: "Thanks for Connecting !",
            onTap: () {
              Get.find<CommonController>().fetchProfileData();
              Get.find<CommonController>().loadTeamFromStorage();
              Get.offAllNamed(Routes.MAIN);
            },
          ),
        );
      } else {
        loginError.value = loginResponse.message ?? 'Login failed';
      }
    } catch (e) {
      loginError.value = "Something went wrong";
    }
  } */

  final mobileNumberController = TextEditingController();
  RxInt isValidd = (-1).obs;
  RxString countryCodee = "+91".obs;
  RxString numberError = "".obs;

  void onCountdownFinish() {
    isResendVisible.value = true;
  }

  void openPhoneNumberBottomSheet() {
    final formKey = GlobalKey<FormState>();
    isValidd.value = -1;
    numberError.value = "";

    Get.bottomSheet(
      Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Gap(12),
              Center(
                child: Container(
                  height: 5,
                  width: 50,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const Gap(24),
              Text("Mobile Number", style: MyTexts.medium20.copyWith(color: Colors.black)),
              const Gap(5),
              CommonPhoneField(
                controller: mobileNumberController,
                focusNode: FocusNode(),
                isValid: isValidd,
                customErrorMessage: numberError,
                onCountryCodeChanged: (code) {
                  countryCodee.value = code;
                },
              ),
              const Gap(15),
              RoundedButton(
                buttonName: "Continue",
                onTap: () async {
                  isValidd.value = -1;
                  numberError.value = "";

                  if (!formKey.currentState!.validate()) return;

                  // final mobileNumber = mobileNumberController.text.trim();
                  // final mobileError = await Validate.validateMobileNumberAsync(
                  //   mobileNumber,
                  //   countryCode: countryCode.value,
                  // );
                  //
                  // if (mobileError != null && mobileError.isNotEmpty) {
                  //   numberError.value = mobileError;
                  //   isValid.value = 1;
                  //   return;
                  // }

                  hideKeyboard();

                  try {
                    resetOtpState();
                    final sent = await verifyMobileNumber();
                    if (!sent) return;

                    if (Get.isBottomSheetOpen == true) {
                      Get.back();
                    }

                    // Use named route to avoid duplicates
                    resetOtpState();
                    Get.to(
                      () => OtpVerificationView(
                        isLoading: isLoading,
                        otpError: loginError,
                        onTap: () async {
                          await sendOtp().then((val) {
                            startTimer();
                          });
                        },
                        countdownController: countdownController,
                        isResendVisible: isResendVisible,
                        otpController: otpController,
                        onCompleted: (value) {
                          verifyOtp();
                        },
                        onFinished: () {
                          onCountdownFinish();
                        },
                      ),
                    );
                    startTimer();
                    // await Get.offNamed(Routes.OTP_Verification);
                  } finally {}
                },
              ),
              const Gap(10),
            ],
          ),
        ),
      ),
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ).whenComplete(() {
      FocusManager.instance.primaryFocus?.unfocus();
    });
  }

  final countdownController = CountdownController(autoStart: true);

  Future<String?> validateNumberAvailability(String number) async {
    return await Validate.validateMobileNumberAsync(number, countryCode: countryCode.value);
  }

  Future<bool> verifyMobileNumber() async {
    try {
      // final availabilityError = await validateNumberAvailability(
      //   mobileNumberController.text,
      // );
      // if (availabilityError != null && availabilityError.isNotEmpty) {
      //   numberError.value = availabilityError;
      //   return false;
      // }

      // Send OTP if mobile number is available
      if (!otpSend.value) {
        final otpResponse = await SignUpService().teamSendOtp(
          mobileNumber: mobileNumberController.text,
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

  void startTimer() {
    isResendVisible.value = false;
    countdownController.restart();
  }

  Future<void> sendOtp() async {
    try {
      final otpResponse = await SignUpService().teamResendOtp(
        mobileNumber: mobileNumberController.text,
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

  final otpController = TextEditingController();

  final otpSend = false.obs;
  final otpVerify = false.obs;
  RxBool isVerified = false.obs;
  RxBool isResendVisible = false.obs;

  // Verify OTP method
  Future<void> verifyOtp() async {
    try {
      // Get FCM token and device type
      final fcmToken = await FCMService.getFCMToken();
      final deviceType = FCMService.getDeviceType();

      final loginResponse = await LoginService().teamLogin(
        mobileNumber: mobileNumberController.text,
        otp: otpController.text,
        fcmToken: fcmToken,
        deviceType: deviceType,
      );

      if (loginResponse.success == true) {
        otpVerify.value = true;
        SnackBars.successSnackBar(content: 'OTP verified successfully!');
        if (Get.isBottomSheetOpen == true) {
          Get.back();
        }
        myPref.setIsTeamLogin(true);
        myPref.setDashboard("marketplace");
        myPref.setRole("partner");
        if (loginResponse.data?.token != null) {
          myPref.setToken(loginResponse.data?.token ?? '');
        }

        if (loginResponse.data?.user != null) {
          myPref.setUserModel(loginResponse.data?.user ?? UserMainModel());
        }
        final permissionsValue = extractPermissions(
          loginResponse.data?.teamMember,
        );
        myPref.setPermissions(permissionsValue);

        Get.offAll(
          () => SuccessScreen(
            title: "Success!",
            header: "Thanks for Connecting !",
            onTap: () {
              Get.find<CommonController>().fetchProfileData();
              Get.offAllNamed(Routes.MAIN);
            },
          ),
        );
      } else {
        SnackBars.errorSnackBar(
          content: loginResponse.message ?? 'Failed to verify OTP',
        );
      }
    } catch (e) {
      loginError.value = "An unexpected error occurred: $e";
      if (kDebugMode) {
        log(e.toString());
      }
    }
  }
}

String extractPermissions(TeamMemberModel? data) {
  if (data == null) return '';
  return data.roles?.map((r) => r.functionalities ?? '').where((e) => e.isNotEmpty).join(',') ?? '';
}
