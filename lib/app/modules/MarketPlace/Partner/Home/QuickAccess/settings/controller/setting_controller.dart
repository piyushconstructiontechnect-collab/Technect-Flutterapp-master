import 'dart:developer';

import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/Authentication/forgotPassword/views/otp_verification_view.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/QuickAccess/settings/model/logged_in_device_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/QuickAccess/settings/services/SettingService.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/QuickAccess/settings/views/setting_view.dart';
import 'package:timer_count_down/timer_controller.dart';

class SettingController extends GetxController {
  RxBool isNotification = false.obs;
  RxBool isSavedLogin = false.obs;
  RxBool isDarkMode = false.obs;
  RxBool isLightMode = true.obs;
  final CommonController commonController = Get.find<CommonController>();
  RxBool get useMockData => commonController.isMockMode;


  final mobileController = TextEditingController();
  final passwordController = TextEditingController();
  final otpController = TextEditingController();

  final isPasswordVisible = false.obs;
  final isOtpStep = false.obs;
  final isLoading = false.obs;

  RxInt isValid = (-1).obs;
  RxString countryCode = "".obs;

  RxList<SessionData> sessionsList = <SessionData>[].obs;
  RxBool isSessionsLoading = false.obs;

  bool _validateInputs() {
    if (mobileController.text.isEmpty) {
      SnackBars.errorSnackBar(content: 'Please enter mobile number');
      return false;
    }
    if (mobileController.text.length < 10) {
      SnackBars.errorSnackBar(content: 'Please enter a valid mobile number');
      return false;
    }
    if (passwordController.text.isEmpty) {
      SnackBars.errorSnackBar(content: 'Please enter your password');
      return false;
    }
    return true;
  }

  SettingService settingService = SettingService();

  final countdownController = CountdownController(autoStart: true);
  RxBool isResendVisible = false.obs;

  Future<void> deactivateAccount() async {
    try {
      isLoading.value = true;

      final response = await settingService.deactivateAccount();

      if (response["message"].toString().isNotEmpty) {
        // ✅ Local data clear karo
        await myPref.logout();
        Get.offAllNamed(Routes.ON_BOARDING);

        Get.rawSnackbar(
          title: "Account Deactivated",
          message: response["message"] ?? "Your account has been deactivated",
          backgroundColor: Colors.orange,
          icon: const Icon(Icons.pause_circle_filled, color: Colors.white),
        );
      } else {
        Get.rawSnackbar(
          title: "Error",
          message: response["message"] ?? "Something went wrong",
          backgroundColor: Colors.red,
        );
      }
    } catch (e) {
      Get.printError(info: 'Error deactivating account: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void startTimer() {
    isResendVisible.value = false;
    countdownController.restart();
  }

  void onCountdownFinish() {
    isResendVisible.value = true;
  }

  Future<void> requestOtp({required bool isDeactivate, required String actionType}) async {
    if (!_validateInputs()) return;
    isLoading.value = true;

    try {
      final otpResponse = await settingService.sendOtp(
        isDeactivate: isDeactivate,
        countryCode: countryCode.value,
        mobileNumber: mobileController.text,
        password: passwordController.text,
      );

      if (otpResponse.success == true) {
        isOtpStep.value = true;
        Get.to(
          () => OtpVerificationView(
            isLoading: isLoading,
            isBackToLogin: false,
            onTap: () {
              // await sendOtp().then((val) {
              startTimer();
              // });
            },
            countdownController: countdownController,
            isResendVisible: isResendVisible,
            otpController: otpController,
            onCompleted: (value) {
              confirmAction(actionType: actionType, isDeactivate: isDeactivate);
            },
            onFinished: () {
              onCountdownFinish();
            },
          ),
        );
        SnackBars.successSnackBar(content: 'OTP sent successfully');
      } else {
        SnackBars.errorSnackBar(content: otpResponse.message ?? 'Failed to send OTP');
      }
    } catch (e) {
      isLoading.value = false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> confirmAction({String? actionType, required bool isDeactivate}) async {
    if (otpController.text.isEmpty) {
      SnackBars.errorSnackBar(content: 'Please enter OTP');
      return;
    }
    if (otpController.text.length < 4) {
      SnackBars.errorSnackBar(content: 'Please enter a valid OTP');
      return;
    }
    isLoading.value = true;
    try {
      final otpResponse = await settingService.verifyOtp(
        isDeactivate: isDeactivate,
        countryCode: countryCode.value,
        mobileNumber: mobileController.text,
        otp: otpController.text,
      );

      if (otpResponse.success == true) {
        myPref.clear();
        Get.offAll(() => SuccessAction(actionType: actionType ?? ""));
      } else {
        SnackBars.errorSnackBar(content: otpResponse.message ?? 'OTP verification failed');
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: "Something went wrong");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> notificationToggle({required bool isNotification}) async {
    isLoading.value = true;
    try {
      final otpResponse = await settingService.notificationToggle(
        isNotificationSend: isNotification,
      );

      if (otpResponse.success == true) {
        Get.find<CommonController>().profileData.value.data?.user?.isNotificationSend =
            isNotification;
        Get.find<CommonController>().profileData.refresh();

        SnackBars.successSnackBar(content: otpResponse.message ?? "");
      } else {
        SnackBars.errorSnackBar(content: otpResponse.message ?? 'Failed to send OTP');
      }
    } catch (e) {
      isLoading.value = false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchSessions() async {
    isSessionsLoading.value = true;
    try {
      if (useMockData.value) {
        await Future.delayed(const Duration(milliseconds: 800)); // Simulate network delay
        final mockData = [
          SessionData(
            id: "1",
            deviceName: "Samsung A34",
            deviceType: "android",
            location: "Garuda Bhive, BTM Bangalore",
            ipAddress: "192.168.1.1",
            loginTime: "5th Aug 2025, 4:55 pm",
            isCurrentDevice: true,
          ),
          SessionData(
            id: "2",
            deviceName: "Alok's Windows",
            deviceType: "web",
            location: "Mumbai, India",
            ipAddress: "103.21.12.5",
            loginTime: "4th Aug 2025, 10:20 am",
            isCurrentDevice: false,
          ),
          SessionData(
            id: "3",
            deviceName: "iPhone 15 Pro",
            deviceType: "ios",
            location: "Gurgaon, India",
            ipAddress: "152.1.2.3",
            loginTime: "3rd Aug 2025, 11:45 pm",
            isCurrentDevice: false,
          ),
        ];
        sessionsList.assignAll(mockData);
      } else {
        final response = await settingService.getActiveSessions();
        if (response.success == true && response.data != null) {
          sessionsList.assignAll(response.data!);
        }
      }
    } catch (e) {
      log("Error fetching sessions: $e");
    } finally {
      isSessionsLoading.value = false;
    }
  }

  Future<void> removeSession(String sessionId) async {
    isLoading.value = true;
    try {
      if (useMockData.value) {
        await Future.delayed(const Duration(milliseconds: 500));
        sessionsList.removeWhere((element) => element.id == sessionId);
        SnackBars.successSnackBar(content: "Session logged out successfully");
      } else {
        final response = await settingService.logoutSession(sessionId);
        if (response["success"] == true) {
          sessionsList.removeWhere((element) => element.id == sessionId);
          SnackBars.successSnackBar(content: "Session logged out successfully");
        } else {
          SnackBars.errorSnackBar(content: response["message"] ?? "Failed to logout session");
        }
      }
    } catch (e) {
      log("Error logging out session: $e");
      SnackBars.errorSnackBar(content: "Something went wrong");
    } finally {
      isLoading.value = false;
    }
  }

  void toggleSavedLogin(bool value) {
    isSavedLogin.value = value;
    myPref.rememberMe.val = value;
    // We do not clear credentials here anymore, so that toggling back ON
    // works as requested by the user.
  }

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    isNotification.value =
        Get.find<CommonController>().profileData.value.data?.user?.isNotificationSend ?? false;
    isSavedLogin.value = myPref.isRememberMeEnabled();
  }
}
