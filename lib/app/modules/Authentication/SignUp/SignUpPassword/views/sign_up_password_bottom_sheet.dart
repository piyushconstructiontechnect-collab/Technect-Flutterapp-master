import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/utils/validators.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpPassword/controllers/sign_up_password_controller.dart';

class SetPasswordBottomSheet extends StatelessWidget {
  SetPasswordBottomSheet({super.key});

  final controller = Get.put(SignUpPasswordController());
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 10,
          bottom: 8,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 5,
                width: 60,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                "Set Password",
                style: MyTexts.medium20.copyWith(color: Colors.black, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(
                "This helps us keep you protected",
                style: MyTexts.regular14.copyWith(color: Colors.grey),
              ),
              const SizedBox(height: 30),
              Obx(
                () => CommonTextField(
                  headerText: "Enter Password",
                  hintText: "Enter your password",
                  controller: controller.passwordController,
                  obscureText: !controller.isPasswordVisible.value,
                  validator: validatePassword,
                  suffixIcon: IconButton(
                    onPressed: controller.togglePasswordVisibility,
                    icon: Icon(
                      controller.isPasswordVisible.value ? Icons.visibility : Icons.visibility_off,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Obx(
                () => CommonTextField(
                  headerText: "Confirm Password",
                  hintText: "Re-enter your password",
                  controller: controller.confirmPasswordController,
                  obscureText: !controller.isConfirmPasswordVisible.value,
                  validator: (val) =>
                      validateConfirmPassword(val, controller.passwordController.text),
                  // suffixIcon: IconButton(
                  //   onPressed: controller.toggleConfirmPasswordVisibility,
                  //   icon: Icon(
                  //     controller.isConfirmPasswordVisible.value
                  //         ? Icons.visibility
                  //         : Icons.visibility_off,
                  //     color: Colors.grey,
                  //   ),
                  // ),
                ),
              ),
              const SizedBox(height: 15),
              Align(
                child: Text(
                  "Tip- Use both uppercase and lowercase, numbers and special characters",
                  style: MyTexts.regular12.copyWith(color: Colors.grey),
                ),
              ),
              const SizedBox(height: 30),
              RoundedButton(
                buttonName: "Continue",
                onTap: () {
                  if (formKey.currentState!.validate()) {
                    controller.signUpComplete();
                  }
                },
              ),
              const SizedBox(height: 20),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  text: "By continuing you agree to our ",
                  style: MyTexts.regular13.copyWith(color: Colors.grey.shade800),
                  children: [
                    TextSpan(
                      text: "Terms & Conditions",
                      style: MyTexts.regular13.copyWith(color: MyColors.primary),
                    ),
                    TextSpan(
                      text: " and ",
                      style: MyTexts.regular13.copyWith(color: Colors.grey.shade800),
                    ),
                    TextSpan(
                      text: "Privacy Policy",
                      style: MyTexts.regular13.copyWith(color: MyColors.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
