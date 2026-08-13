import 'package:construction_technect/app/core/utils/common_appbar.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/utils/validators.dart';
import 'package:construction_technect/app/modules/Authentication/forgotPassword/controllers/forgot_password_controller.dart';
import 'package:construction_technect/app/modules/Authentication/forgotPassword/views/widget/save_pass_widget.dart';

class ResetPasswordView extends StatelessWidget {
  ResetPasswordView({super.key});

  final controller = Get.find<ForgotPasswordController>();
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: hideKeyboard,
      child: Container(
        margin: const EdgeInsets.only(top: 50),
        padding: const EdgeInsets.only(),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: LoaderWrapper(
          isLoading: controller.isLoading,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Gap(12),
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
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.sw),
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CommonAppBar(
                          backgroundColor: Colors.transparent,
                          title: Obx(() => Text(controller.resetTitle.value)),
                          isCenter: false,
                          leading: GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: const Padding(
                              padding: EdgeInsets.zero,
                              child: Icon(
                                Icons.arrow_back_ios_new_sharp,
                                color: Colors.black,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        const Gap(24),
                        Obx(() {
                          return CommonTextField(
                            validator: validatePassword,
                            textInputAction: TextInputAction.next,
                            headerText: "Enter your new password",
                            controller: controller.newPasswordController,
                            obscureText: !controller.isNewPasswordVisible.value,
                            hintText: "Enter Your new password",
                            showDivider: true,
                            suffixIcon: GestureDetector(
                              onTap: () =>
                                  controller.toggleNewPasswordVisibility(),
                              child: Icon(
                                controller.isNewPasswordVisible.value
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: MyColors.primary,
                              ),
                            ),
                          );
                        }),
                        SizedBox(height: 2.h),
                        Obx(() {
                          return CommonTextField(
                            validator: (val) => validateConfirmPassword(
                              val,
                              controller.newPasswordController.text,
                            ),
                            textInputAction: TextInputAction.done,
                            headerText: "Re-enter new password",
                            controller: controller.confirmPasswordController,
                            obscureText:
                                !controller.isConfirmPasswordVisible.value,
                            hintText: "Re-enter new password",
                            showDivider: true,
                            suffixIcon: GestureDetector(
                              onTap: () =>
                                  controller.toggleConfirmPasswordVisibility(),
                              child: Icon(
                                controller.isConfirmPasswordVisible.value
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: MyColors.primary,
                              ),
                            ),
                          );
                        }),
                        SavePassWidget(
                          state: controller.rememberMe,
                          onChanged: (val) => controller.rememberMe.value = val,
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: RoundedButton(
                    buttonName: "Submit",
                    onTap: () {
                      if (formKey.currentState!.validate()) {
                        controller.resetPassword();
                      }
                    },
                  ),
                ),
                SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 10),
                const Gap(20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
