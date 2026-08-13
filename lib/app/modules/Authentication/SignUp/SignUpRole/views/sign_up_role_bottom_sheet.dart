import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpRole/controllers/sign_up_role_controller.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpRole/views/Signup_SucessFully_Screen.dart';

class SignUpRoleBottomSheet extends StatelessWidget {
  SignUpRoleBottomSheet({super.key});

  final controller = Get.put(SignUpRoleController());
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: hideKeyboard,
      child: Container(
        constraints: BoxConstraints(maxHeight: Get.height * 0.9),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 10,
          bottom: MediaQuery.of(context).padding.bottom + 20,
        ),
        child: Obx(() {
          final role = controller.selectedFinalRole.value;
          final showDetails = role.isNotEmpty;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle (existing)
              Container(
                height: 5,
                width: 60,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 24),

              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Title (existing)
                      Text(
                        "Select Your Role",
                        style: MyTexts.bold18.copyWith(color: Colors.black),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "You can switch it later",
                        style: MyTexts.regular14.copyWith(color: Colors.grey),
                      ),
                      const SizedBox(height: 30),

                      // Role cards (existing – same _roleOptionButton)
                      Row(
                        children: [
                          Expanded(
                            child: _roleOptionButton(
                              role: "partner",
                              type: "Merchant",
                              subtitle:
                              "Sell construction materials & equipment.",
                              icon: Asset.contractor,
                              isSelected: role == "partner",
                              onTap: () {
                                controller.selectedFinalRole.value = "partner";
                                myPref.setRole("partner");
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _roleOptionButton(
                              role: "connector",
                              type: "Connector",
                              subtitle:
                              "Buy materials & equipment for your projects.",
                              icon: Asset.houseOwner,
                              isSelected: role == "connector",
                              onTap: () {
                                controller.selectedFinalRole.value =
                                "connector";
                                myPref.setRole("connector");
                              },
                            ),
                          ),
                        ],
                      ),

                      // ─── Existing SignUpMoreDetailsBottomSheet content ───
                      // same form, same fields, same logic – sirf yahan expand
                      if (showDetails) ...[
                        const SizedBox(height: 28),
                        Align(
                          child: Text(
                            role == "connector"
                                ? "Aadhar Verification"
                                : "Company Details",
                            style: MyTexts.medium16
                                .copyWith(color: MyColors.primary),
                          ),
                        ),
                        const Gap(8),
                        Align(
                          child: Text(
                            role == "connector"
                                ? "This will help us verify you"
                                : "Enter your GSTIN to fetch your Company Details",
                            style: MyTexts.medium13
                                .copyWith(color: MyColors.primary),
                          ),
                        ),
                        const SizedBox(height: 20),

                        Form(
                          key: formKey,
                          child: Column(
                            children: [
                              // Aadhaar (exactly from SignUpMoreDetailsBottomSheet)
                              // Aadhaar (connector) – existing CommonTextField
                              if (role == "connector") ...{
                                CommonTextField(
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return "Please enter Aadhaar number";
                                    }
                                    if (value.length != 12) {
                                      return "Aadhaar must be 12 digits";
                                    }
                                    return null;
                                  },
                                  headerText: "Aadhaar card",
                                  hintText: "Enter your Aadhaar card",
                                  controller: controller.aadhaarController,
                                  isRed: true,
                                  suffixPadding: 0,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(12),
                                  ],
                                  suffixIcon: GestureDetector(
                                    behavior: HitTestBehavior.opaque, // ✅ tap miss na ho
                                    onTap: () async {
                                      // keyboard band
                                      FocusManager.instance.primaryFocus?.unfocus();

                                      final value = controller.aadhaarController.text.trim();

                                      if (value.isEmpty) {
                                        SnackBars.errorSnackBar(content: "Please enter Aadhaar number");
                                        return;
                                      }
                                      if (value.length != 12) {
                                        SnackBars.errorSnackBar(content: "Aadhaar must be 12 digits");
                                        return;
                                      }

                                      // form validate (optional but safe)
                                      if (formKey.currentState != null &&
                                          !formKey.currentState!.validate()) {
                                        return;
                                      }

                                      controller.isVerified.value = true;

                                      await controller.sendOTPAadhar();

                                      if (controller.otpSend.value) {
                                        controller.showBottomSheet(); // OTP sheet
                                      }
                                    },
                                    child: SizedBox(
                                      width: 120,
                                      child: Center(
                                        child: Text(
                                          "Fetch Details",
                                          style: MyTexts.medium16.copyWith(color: MyColors.primary),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              }
                              // GST (exactly from SignUpMoreDetailsBottomSheet)
                              else ...{
                                CommonTextField(
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return "Please enter GSTIN";
                                    }
                                    return null;
                                  },
                                  headerText: "GSTIN",
                                  hintText: "Enter GSTIN number",
                                  controller: controller.gstController,
                                  isRed: true,
                                  suffixPadding: 0,
                                  suffixIcon: GestureDetector(
                                    onTap: () async {
                                      await controller
                                          .validateGSTAvailability();
                                      await controller.verifyGSTDetails();
                                    },
                                    child: SizedBox(
                                      width: 120,
                                      child: Center(
                                        child: Text(
                                          "Fetch Details",
                                          style: MyTexts.medium16.copyWith(
                                              color: MyColors.primary),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              },

                              if (role != "connector") const SizedBox(height: 20),

                              // DETAILS CONTAINER (exactly from SignUpMoreDetailsBottomSheet)
                              if (role != "connector")
                                Obx(() {
                                  if (!controller.isVerified.value &&
                                      !controller.isGSTValid.value) {
                                    return const SizedBox.shrink();
                                  }

                                  return Container(
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        if (role != "connector")
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 14),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  role == "connector"
                                                      ? Icons
                                                      .credit_card_outlined
                                                      : Icons.business_outlined,
                                                  size: 18,
                                                  color: Colors.grey.shade800,
                                                ),
                                                const SizedBox(width: 12),
                                                Text(
                                                  role == "connector"
                                                      ? "Aadhaar number"
                                                      : "Company Name",
                                                  style: MyTexts.regular13
                                                      .copyWith(
                                                      color: Colors
                                                          .grey.shade800),
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 10,
                                                      vertical: 6,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color:
                                                      Colors.grey.shade100,
                                                      borderRadius:
                                                      BorderRadius.circular(
                                                          8),
                                                    ),
                                                    child: Text(
                                                      role == "connector"
                                                          ? controller
                                                          .aadhaarController
                                                          .text
                                                          : controller
                                                          .detailsGST
                                                          .value
                                                          .gstDetails
                                                          ?.tradeName ??
                                                          "",
                                                      style: MyTexts.regular13
                                                          .copyWith(
                                                          color: Colors
                                                              .black87),
                                                      textAlign:
                                                      TextAlign.start,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        if (role != "connector")
                                          Divider(
                                              height: 1,
                                              thickness: 1,
                                              color: Colors.grey.shade200),
                                        if (role != "connector")
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 14),
                                            child: Row(
                                              mainAxisAlignment:
                                              MainAxisAlignment
                                                  .spaceBetween,
                                              children: [
                                                Icon(
                                                  Icons.location_on_outlined,
                                                  size: 18,
                                                  color: Colors.grey.shade800,
                                                ),
                                                const SizedBox(width: 12),
                                                Text(
                                                  "Location",
                                                  style: MyTexts.regular13
                                                      .copyWith(
                                                      color: Colors
                                                          .grey.shade800),
                                                ),
                                                const SizedBox(width: 40),
                                                Expanded(
                                                  child: Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 10,
                                                      vertical: 6,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color:
                                                      Colors.grey.shade100,
                                                      borderRadius:
                                                      BorderRadius.circular(
                                                          8),
                                                    ),
                                                    child: Text(
                                                      role == "connector"
                                                          ? controller
                                                          .detailsAadhar
                                                          .value
                                                          .aadharDetails
                                                          ?.address ??
                                                          ""
                                                          : controller
                                                          .detailsGST
                                                          .value
                                                          .gstDetails
                                                          ?.address ??
                                                          "",
                                                      style: MyTexts.regular13
                                                          .copyWith(
                                                          color: Colors
                                                              .black87),
                                                      textAlign: TextAlign.end,
                                                      maxLines: 2,
                                                      overflow: TextOverflow
                                                          .ellipsis,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                }),
                              if (role != "connector")
                                const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Continue – existing logic, no Get.back() + new sheet
              // Continue
              RoundedButton(
                buttonName: "Continue",
                onTap: role.isEmpty
                    ? null
                    : () async {
                  if (!formKey.currentState!.validate()) return;

                  if (role == "connector") {
                    final value = controller.aadhaarController.text.trim();

                    if (value.isEmpty) {
                      SnackBars.errorSnackBar(content: "Please enter Aadhaar number");
                      return;
                    }
                    if (value.length != 12) {
                      SnackBars.errorSnackBar(content: "Aadhaar must be 12 digits");
                      return;
                    }

                    controller.isVerified.value = true;
                    await controller.sendOTPAadhar();

                    if (controller.otpSend.value) {
                      // OTP sheet upar open – role sheet neeche rahegi (data preserve)
                      controller.showBottomSheet();
                    }
                  } else {
                    // Merchant
                    if (!controller.isGSTValid.value || !controller.isVerified.value) {
                      SnackBars.errorSnackBar(content: "Please verify details first");
                      return;
                    }

                    // Password sheet upar open – role sheet neeche rahegi (data preserve)
                    Get.bottomSheet(
                      // SetPasswordBottomSheet(),
                      Signup_SucessFully_Screen(isSuccess: true,),
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                    );
                  }
                },
              ),
              const SizedBox(height: 10),
            ],
          );
        }),
      ),
    );
  }

  // existing _roleOptionButton – no change
  Widget _roleOptionButton({
    required String icon,
    required String role,
    required String type,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? MyColors.primary.withValues(alpha: 0.1)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? MyColors.primary : Colors.grey.shade200,
            width: 2,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: MyColors.primary.withValues(alpha: 0.2),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Column(
          children: [
            Image.asset(icon, height: 60, width: 60, fit: BoxFit.contain),
            const SizedBox(height: 12),
            Text(
              type,
              style: MyTexts.bold16.copyWith(
                color: isSelected ? MyColors.primary : Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: MyTexts.regular12.copyWith(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}