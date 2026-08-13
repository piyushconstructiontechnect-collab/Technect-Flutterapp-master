import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpPassword/views/sign_up_password_bottom_sheet.dart';
import 'package:construction_technect/app/modules/OnBoarding/view/on_boarding_screen.dart';

class OtpStatusScreen extends StatefulWidget {
  final bool isSuccess;

  const OtpStatusScreen({
    super.key,
    required this.isSuccess,
  });

  @override
  State<OtpStatusScreen> createState() => _OtpStatusScreenState();
}

class _OtpStatusScreenState extends State<OtpStatusScreen> {
  @override
  void initState() {
    super.initState();

    if (widget.isSuccess) {
      Future.delayed(const Duration(seconds: 2), () async {
        // 1. Existing onboarding (background + AutoScrollRow animation)
        Get.offAll(() => const OnboardingScreen());
        // Get.offAllNamed(Routes.ON_BOARDING);


        // 2. Frame ke baad password sheet usi background ke upar
        await Future.delayed(const Duration(milliseconds: 300));

        // Get.bottomSheet(
        // SignUpRoleBottomSheet(),
        // isScrollControlled: true,
        // backgroundColor: Colors.transparent,
        // );

        Get.bottomSheet(
          SetPasswordBottomSheet(),
          isScrollControlled: true,
          backgroundColor: Colors.transparent, // peeche onboarding dikhe
          isDismissible: false,
          enableDrag: false,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: widget.isSuccess ? Colors.green : Colors.red,
              child: Icon(
                widget.isSuccess ? Icons.check : Icons.close,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              widget.isSuccess
                  ? "OTP Verified Successfully"
                  : "OTP Verification Failed",
              style: TextStyle(
                color: widget.isSuccess ? Colors.green : Colors.red,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}