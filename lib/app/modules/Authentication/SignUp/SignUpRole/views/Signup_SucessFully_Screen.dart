import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpRole/views/sign_up_role_bottom_sheet.dart';

class Signup_SucessFully_Screen extends StatefulWidget {
  final bool isSuccess;

  const Signup_SucessFully_Screen({
    super.key,
    required this.isSuccess,
  });

  @override
  State<Signup_SucessFully_Screen> createState() => _Signup_SucessFully_ScreenState();
}

class _Signup_SucessFully_ScreenState extends State<Signup_SucessFully_Screen> {

  @override
  void initState() {
    super.initState();

    if (widget.isSuccess) {
      Future.delayed(const Duration(seconds: 2), () async {
        // Get.offAllNamed(Routes.ON_BOARDING);
        Get.offAllNamed(Routes.MAIN);

        await Future.delayed(const Duration(milliseconds: 300));

        Get.bottomSheet(
          SignUpRoleBottomSheet(),
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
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
              backgroundColor:
              widget.isSuccess ? Colors.green : Colors.red,
              child: Icon(
                widget.isSuccess ? Icons.check : Icons.close,
                color: Colors.white,
                size: 30,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              widget.isSuccess
                  ? "Sign Up Successful"
                  : "Sign Up Unsuccessful Something went wrong,Try again",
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