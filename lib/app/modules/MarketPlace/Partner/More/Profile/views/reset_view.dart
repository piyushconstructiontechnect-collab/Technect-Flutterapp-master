import 'package:construction_technect/app/core/utils/colors.dart';
import 'package:construction_technect/app/core/utils/text_theme.dart';
import 'package:construction_technect/app/core/widgets/commom_phone_field.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/Profile/controllers/reser_password_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

class ResetPasswordBottomSheet extends StatelessWidget {
  const ResetPasswordBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ResetController());

    return DraggableScrollableSheet(
      initialChildSize: 0.55,
      minChildSize: 0.45,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFFF2F2F2),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Drag Line
                Center(
                  child: Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                /// Title
                const Center(
                  child: Text(
                    "Re-Set Password",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                ),

                const SizedBox(height: 8),

                const Center(
                  child: Text(
                    "After this you can login back to your account",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                ),

                const SizedBox(height: 30),

                /// YOUR CUSTOM PHONE FIELD
                Obx(
                  () => CommonPhoneField(
                    headerText: "Enter Phone Number",
                    style: MyTexts.medium14.copyWith(
                      color: MyColors.gra54,
                      fontFamily: MyTexts.SpaceGrotesk,
                    ),
                    controller: controller.mobileNumberController,
                    focusNode: controller.phoneFocusNode,
                    isValid: controller.isValid,
                    customErrorMessage: controller.numberError,
                    // onTap: () async {
                    //   await controller.getPhoneNumber();
                    // },
                    // onCountryCodeChanged: (code) {
                    //   controller.countryCode.value = code;
                    // },
                    // onSubmitted: (val) {
                    //   FocusScope.of(context)
                    //       .requestFocus(controller.emailFocusNode);
                    // },
                  ),
                ),

                const SizedBox(height: 35),

                /// Continue Button
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: Obx(
                    () => ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF243B6B),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: controller.validatePhone,
                      child: const Text(
                        "Continue",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                const Center(
                  child: Text.rich(
                    TextSpan(
                      text: "By continuing you agree to our ",
                      style: TextStyle(fontSize: 12),
                      children: [
                        TextSpan(
                          text: "Terms & Conditions",
                          style: TextStyle(
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        TextSpan(text: " and "),
                        TextSpan(
                          text: "Privacy Policy",
                          style: TextStyle(
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
