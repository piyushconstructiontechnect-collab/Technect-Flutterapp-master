import 'package:construction_technect/app/core/utils/common_appbar.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
//import 'package:construction_technect/app/modules/Authentication/forgotPassword/controllers/forgot_password_controller.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:timer_count_down/timer_controller.dart';
import 'package:timer_count_down/timer_count_down.dart';

class OtpVerificationView extends StatefulWidget {
  final RxBool isLoading;
  final bool? isBackToLogin;
  final RxBool isResendVisible;
  final TextEditingController otpController;
  final Function(String)? onCompleted;
  final Function()? onTap;
  final Function? onFinished;
  final CountdownController countdownController;

  final RxString? otpError;
  final String? mobileNumber;
  final String? email;

  const OtpVerificationView({
    super.key,
    required this.isLoading,
    required this.isResendVisible,
    this.isBackToLogin = true,
    required this.otpController,
    required this.onCompleted,
    required this.onFinished,
    required this.onTap,
    this.otpError,
    required this.countdownController,
    this.mobileNumber,
    this.email,
  });

  @override
  State<OtpVerificationView> createState() => _OtpVerificationViewState();
}

class _OtpVerificationViewState extends State<OtpVerificationView> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return LoaderWrapper(
      isLoading: widget.isLoading,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: const CommonAppBar(
          title: Text("OTP Verification"),
          isCenter: false,
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              const Gap(16),
              if (widget.otpError != null)
                Obx(() => widget.otpError!.value.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          widget.otpError!.value,
                          style: const TextStyle(color: Colors.red, fontSize: 13),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : const SizedBox.shrink()),
              const Gap(16),
              const Gap(16),
              // Optional: Show error if controller has one. 
              // Since OtpVerificationView is generic, we can check for an error via a callback or a passed RxString.
              // For now, I'll assume we might want to pass it or use a common one.
              const Gap(16),
              const Gap(32),
              Center(
                child: SizedBox(
                  width: 290,
                  child: PinCodeTextField(
                    appContext: context,
                    length: 4,
                    useHapticFeedback: true,
                    useExternalAutoFillGroup: true,
                    controller: widget.otpController,
                    onCompleted: widget.onCompleted,
                    keyboardType: TextInputType.number,
                    textStyle: MyTexts.extraBold16.copyWith(
                      color: MyColors.primary,
                    ),
                    pinTheme: PinTheme(
                      shape: PinCodeFieldShape.box,
                      borderRadius: BorderRadius.circular(8),
                      borderWidth: 0.5,
                      fieldHeight: 64,
                      fieldWidth: 64,
                      activeFillColor: MyColors.white,
                      inactiveFillColor: MyColors.white,
                      selectedFillColor: MyColors.white,
                      activeColor: MyColors.primary,
                      inactiveColor: MyColors.gra54EA,
                      selectedColor: MyColors.primary,
                    ),
                    enableActiveFill: true,
                    animationType: AnimationType.fade,
                  ),
                ),
              ),
              const Gap(20),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: MyColors.grayE6,
                  border: Border.all(color: MyColors.grayC2),
                ),
                child: Center(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: "OTP sent to ",
                          style: MyTexts.medium16.copyWith(
                            color: MyColors.gray2E,
                          ),
                        ),
                        if (widget.mobileNumber != null)
                          TextSpan(
                            text: widget.mobileNumber,
                            style: MyTexts.bold16.copyWith(
                              color: MyColors.primary,
                            ),
                          ),
                        if (widget.mobileNumber != null && widget.email != null)
                          TextSpan(
                            text: " and ",
                            style: MyTexts.medium16.copyWith(
                              color: MyColors.gray2E,
                            ),
                          ),
                        if (widget.email != null)
                          TextSpan(
                            text: widget.email,
                            style: MyTexts.bold16.copyWith(
                              color: MyColors.primary,
                            ),
                          ),
                        if (widget.mobileNumber == null && widget.email == null)
                          TextSpan(
                            text: "your email and mobile number",
                            style: MyTexts.medium16.copyWith(
                              color: MyColors.gray2E,
                            ),
                          ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const Gap(20),
              Obx(() {
                return widget.isResendVisible.value
                    ? GestureDetector(
                        onTap: widget.onTap,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Didn’t receive the OTP?  ",
                              style: MyTexts.regular16.copyWith(
                                fontFamily: MyTexts.SpaceGrotesk,
                              ),
                            ),
                            Text(
                              " Resend OTP",
                              style: MyTexts.bold16.copyWith(
                                color: MyColors.primary,
                                fontFamily: MyTexts.SpaceGrotesk,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Countdown(
                        controller: widget.countdownController,
                        seconds: 30,
                        build: (_, double time) {
                          return Text(
                            "Resend in 00:${time.ceil().toString().padLeft(2, '0')}",
                            style: MyTexts.bold16.copyWith(
                              color: MyColors.green,
                            ),
                          );
                        },
                        onFinished: widget.onFinished,
                      );
              }),
              const Gap(32),
              Obx(() => RoundedButton(
                    buttonName: "Verify",
                    onTap: widget.isLoading.value
                        ? null
                        : () {
                            if (widget.otpController.text.length == 4) {
                               widget.onCompleted?.call(widget.otpController.text);
                            } else {
                              // Optional: show local error if not 4 digits
                            }
                          },
                  )),
              const Spacer(),
              if (widget.isBackToLogin == true)
                TextButton(
                  onPressed: () {
                    Get.offAllNamed(Routes.LOGIN);
                  },
                  child: Text(
                    "Back to login",
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w500,
                      color: MyColors.lightBlueSecond,
                      fontFamily: "SpaceGrotesk",
                      decoration: TextDecoration.underline,
                      decorationColor: MyColors
                          .lightBlueSecond, // Optional: Color of the underline
                      decorationThickness:
                          2, // Optional: Thickness of the underline
                      decorationStyle: TextDecorationStyle.solid,
                    ),
                  ),
                ),
              //Gap(MediaQuery.of(context).size.height / 3),

              /*  TextButton(
                  onPressed: () {
                    Get.offAllNamed(Routes.LOGIN);
                  },
                  child: Text(
                    'Back to login',
                    style: MyTexts.medium14.copyWith(
                      color: MyColors.lightBlueSecond,
                      decoration: TextDecoration.underline,
                      decorationColor: MyColors.primary,
                    ),
                  ),
                ), */
            ],
          ),
        ),
      ),
    );
  }

  void showOtpErrorBanner({required String message}) {
    Get.showSnackbar(
      GetSnackBar(
        messageText: Row(
          children: [
            const Icon(
              Icons.info_outline_rounded,
              color: Colors.white,
              size: 18,
            ),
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
        snackPosition: SnackPosition.TOP, // ✅
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
