import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/widgets/common_dropdown.dart';
import 'package:construction_technect/app/modules/Authentication/basic_info/controllers/basic_info_controller.dart';
import 'package:flutter/gestures.dart';

class BasicInfoBottomSheet extends StatelessWidget {
  BasicInfoBottomSheet({super.key});

  final controller = Get.put(BasicInfoController());

  @override
  Widget build(BuildContext context) {
    return Form(
      key: controller.formKey,
      child: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            width: double.maxFinite,
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Drag Indicator
                Container(
                  height: 5,
                  width: 50,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(height: 20),

                Text("Basic Info", style: MyTexts.medium16.copyWith(fontWeight: FontWeight.bold)),

                const SizedBox(height: 6),

                Text(
                  "Let's start with knowing you better",
                  style: MyTexts.medium13.copyWith(color: MyColors.gra54),
                ),

                const SizedBox(height: 25),

                /// First Name
                CommonTextField(
                  headerText: "First Name",
                  hintText: "Enter first name",
                  // isRed: true,
                  controller: controller.firstNameController,
                  focusNode: controller.firstNameFocus,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "First name is required";
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) {
                    FocusScope.of(context).requestFocus(controller.lastNameFocus);
                  },
                ),

                const SizedBox(height: 18),

                /// Last Name
                CommonTextField(
                  headerText: "Last Name",
                  hintText: "Enter last name",
                  // isRed: true,
                  controller: controller.lastNameController,
                  focusNode: controller.lastNameFocus,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Last name is required";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 18),

                /// Designation Dropdown
                CommonDropdown<String>(
                  headerText: "What's your Designation",
                  hintText: "Select designation",
                  items: controller.designationOptions,
                  selectedValue: controller.selectedDesignation,
                  itemLabel: (item) => item,
                  onChanged: (value) {
                    controller.showOtherDesignation.value = (value == 'Others');
                    if (value != 'Others') {
                      controller.otherDesignationController.clear();
                    }
                  },
                  validator: (value) => value == null ? "Please select designation" : null,
                ),

                /// Other Designation Field (Visible only if 'Others' is selected)
                Obx(
                  () => controller.showOtherDesignation.value
                      ? Column(
                          children: [
                            const Gap(18),
                            CommonTextField(
                              headerText: "Enter Other Designation",
                              hintText: "Other designation",
                              controller: controller.otherDesignationController,
                              validator: (value) {
                                if (controller.showOtherDesignation.value &&
                                    (value == null || value.trim().isEmpty)) {
                                  return "Other designation is required";
                                }
                                return null;
                              },
                            ),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),

                const SizedBox(height: 30),

                /// Continue Button
                Obx(
                  () => SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: controller.isButtonEnabled.value ? controller.onContinue : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: controller.isButtonEnabled.value
                            ? MyColors.primary
                            : MyColors.grey1,
                        disabledBackgroundColor: MyColors.grey1,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        "Continue",
                        style: MyTexts.medium14.copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
