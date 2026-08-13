import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpPassword/views/sign_up_password_bottom_sheet.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpRole/views/sign_up_role_bottom_sheet.dart';
import 'package:construction_technect/app/modules/OnBoarding/view/on_boarding_screen.dart';

class SetPasswordConfirmation extends StatefulWidget {
  final bool isSuccess;

  const SetPasswordConfirmation({super.key, required this.isSuccess});

  @override
  State<SetPasswordConfirmation> createState() =>
      _SetPasswordConfirmationState();
}

class _SetPasswordConfirmationState extends State<SetPasswordConfirmation> {
  @override
  void initState() {
    super.initState();

    if (widget.isSuccess) {
      Future.delayed(const Duration(seconds: 2), () async {
        // 1. Existing onboarding (background + AutoScrollRow animation)
        //         Get.offAll(() => const OnboardingScreen());
        Get.offAllNamed(Routes.ON_BOARDING);

        await Future.delayed(const Duration(milliseconds: 300));

        Get.bottomSheet(
          SignUpRoleBottomSheet(),
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
        );

        // Get.bottomSheet(
        //   SetPasswordBottomSheet(),
        //   isScrollControlled: true,
        //   backgroundColor: Colors.transparent, // peeche onboarding dikhe
        //   isDismissible: false,
        //   enableDrag: false,
        // );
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
                  ? "Password is been Re-set \n Please log in using app with New Password"
                  : "Password Reset Failed \n We couldn't reset your password at this time.\n Please try again.",
              textAlign: TextAlign.center,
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
