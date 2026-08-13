
import 'package:construction_technect/app/core/utils/imports.dart';

import 'package:construction_technect/app/core/widgets/commom_phone_field.dart';
import 'package:construction_technect/app/modules/Authentication/forgotPassword/bindings/forgot_password_binding.dart';
import 'package:construction_technect/app/modules/Authentication/forgotPassword/views/forgot_password_view.dart';
import 'package:construction_technect/app/modules/Authentication/forgotPassword/views/widget/save_pass_widget.dart';
import 'package:construction_technect/app/modules/Authentication/login/controllers/login_controller.dart';
import 'package:flutter/gestures.dart';

// ignore: must_be_immutable
class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return _buildMainLoginBody(context);
  }

  Widget _buildMainLoginBody(BuildContext context) {
    return LoaderWrapper(
      isLoading: controller.isLoading,
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Form(
          key: controller.formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                height: 5,
                width: 50,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const Gap(12),
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                  'Login',
                  style: MyTexts.medium20.copyWith(color: Colors.black),
                ),
              ),
              const Gap(16),

              /// Phone Field
              CommonPhoneField(
                headerText: "Mobile Number",
                isRed: true,
                controller: controller.mobileController,
                focusNode: controller.mobileFocusNode,
                onTap: () async {
                  await controller.getPhoneNumber();
                },
                isValid: controller.isValid,
                customErrorMessage: controller.mobileValidationError,
                onCountryCodeChanged: (code) {
                  controller.countryCode.value = code;
                },
                onSubmitted: (val) {
                  FocusScope.of(Get.context!)
                      .requestFocus(controller.mobileFocusNode);
                },
              ),
              const Gap(16),

              /// Password
              Obx(() {
                return CommonTextField(
                  bgColor: MyColors.white,
                  textInputAction: TextInputAction.done,
                  headerText: "Password",
                  isRed: true,
                  focusNode: controller.passwordFocusNode,
                  controller: controller.passwordController,
                  obscureText: !controller.isPasswordVisible.value,
                  hintText: "Password",
                  validator: (val) {
                    if ((val ?? "").isEmpty) {
                      return "Please enter your password";
                    }
                    return null;
                  },
                  showDivider: true,
                  suffixIcon: GestureDetector(
                    onTap: () => controller.togglePasswordVisibility(),
                    child: Icon(
                      controller.isPasswordVisible.value
                          ? Icons.visibility
                          : Icons.visibility_off,
                      color: MyColors.primary,
                    ),
                  ),
                );
              }),
              const Gap(8),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () {
                      ForgotPasswordBinding().dependencies();
                      Get.bottomSheet(
                        const ForgotPasswordView(title: 'Forgot Password'),
                        isScrollControlled: true,
                      );
                    },
                    child: Text(
                      'Forgot Password?',
                      style: MyTexts.medium14.copyWith(
                        color: MyColors.primary,
                        decorationColor: MyColors.primary,
                      ),
                    ),
                  ),
                  SavePassWidget(
                    state: controller.rememberMe,
                    onChanged: (val) =>
                    controller.rememberMe.value = val,
                  ),
                ],
              ),

              Obx(() => controller.loginError.value.isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        controller.loginError.value,
                        style: MyTexts.medium14.copyWith(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : const SizedBox.shrink()),

              Obx(
                    () => RoundedButton(
                      buttonName: "Login",
                  onTap: controller.isLoading.value
                      ? null
                      : () {
                    controller.loginError.value = "";

                    if (controller.formKey.currentState?.validate() ?? false) {
                      hideKeyboard();
                      controller.login();
                    }
                  },
                ),
              ),
              const Gap(16),

              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: MyTexts.medium12.copyWith(color: MyColors.gra54),
                  children: [
                    const TextSpan(text: "By continuing you agree to our "),
                    TextSpan(
                      text: "Terms & Conditions",
                      style: MyTexts.medium12.copyWith(
                        color: MyColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                      recognizer: TapGestureRecognizer()..onTap = () {},
                    ),
                    const TextSpan(text: " and "),
                    TextSpan(
                      text: "Privacy Policy",
                      style: MyTexts.medium12.copyWith(
                        color: MyColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                      recognizer: TapGestureRecognizer()..onTap = () {},
                    ),
                  ],
                ),
              ),

              const Gap(16),

              Row(
                children: [
                  Expanded(
                    child: Divider(
                        color: MyColors.grayD4,
                        indent: 10.sw,
                        thickness: 1),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 2.w),
                    child: Text(
                      'Or',
                      style: MyTexts.medium13.copyWith(
                        color: MyColors.greySecond,
                        fontFamily: MyTexts.SpaceGrotesk,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Divider(
                        color: MyColors.grayD4,
                        endIndent: 10.sw,
                        thickness: 1),
                  ),
                ],
              ),

              const Gap(16),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () async {
                      await controller.loginWithGoogle();
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: MyColors.grayD4),
                      ),
                      height: 4.sh,
                      child: Padding(
                        padding: const EdgeInsets.all(6.0),
                        child: Image.asset(Asset.googleIcon),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.sw),
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: MyColors.grayD4),
                      ),
                      height: 4.sh,
                      child: Padding(
                        padding: const EdgeInsets.all(6.0),
                        child: Image.asset(Asset.facebookIcon),
                      ),
                    ),
                  ),
                ],
              ),

              const Gap(4),
            ],
          ),
        ),
      ),
    );
  }
}
