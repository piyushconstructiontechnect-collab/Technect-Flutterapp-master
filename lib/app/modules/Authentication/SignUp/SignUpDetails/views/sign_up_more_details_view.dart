import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpPassword/views/sign_up_password_bottom_sheet.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpRole/controllers/sign_up_role_controller.dart';

class SignUpMoreDetailsBottomSheet extends GetView<SignUpRoleController> {
  SignUpMoreDetailsBottomSheet({super.key});

  final formKey = GlobalKey<FormState>();
  final role = myPref.getRole();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: hideKeyboard,
      child: Container(
        height: Get.height * 0.55,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            /// Top Drag Handle
            const SizedBox(height: 10),
            Container(
              width: 97,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            const SizedBox(height: 12),

            /// Title
            Align(
              child: Text(
                role == "connector" ? "Aadhar Verification" : "Company Details",
                style: MyTexts.medium16.copyWith(color: MyColors.primary),
              ),
            ),
            const Gap(8),
            Align(
              child: Text(
                role == "connector"
                    ? "This will help us verify you"
                    : "Enter your GSTIN to fetch your Company Details",
                style: MyTexts.medium13.copyWith(color: MyColors.primary),
              ),
            ),

            const SizedBox(height: 20),

            /// FORM
            Expanded(
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    children: [
                      /// Aadhaar Field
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
                          suffixIcon: GestureDetector(
                            onTap: () async {
                              if (!formKey.currentState!.validate()) return;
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
                                controller.showBottomSheet();
                              }
                            },
                            child: SizedBox(
                              width: 120,
                              // decoration: BoxDecoration(
                              //   // color: MyColors.primary,
                              //   borderRadius: const BorderRadius.all(Radius.circular(9.5)),
                              //   border: Border.all(width: 1.5, color: Color(0xFFC7D6FB)),
                              // ),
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
                      /// GST FIELD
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
                              await controller.validateGSTAvailability();
                              await controller.verifyGSTDetails();
                            },
                            child: SizedBox(
                              width: 120,
                              // decoration: BoxDecoration(
                              //   // color: MyColors.primary,
                              //   borderRadius: const BorderRadius.all(Radius.circular(9.5)),
                              //   border: Border.all(width: 1.5, color: MyColors.primary),
                              // ),
                              child: Center(
                                child: Text(
                                  "Fetch Details",
                                  style: MyTexts.medium16.copyWith(color: MyColors.primary),
                                ),
                              ),
                            ),
                          ),
                        ),
                      },
                      if(role != "connector")
                      const SizedBox(height: 20),

                      /// DETAILS CONTAINER
                      if(role != "connector")
                      Obx(() {
                        if (!controller.isVerified.value && !controller.isGSTValid.value) {
                          return const SizedBox.shrink();
                        }

                        return Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            // border: Border.all(color: MyColors.grayE6),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              /// ✅ Header
                              // Container(
                              //   width: double.infinity,
                              //   padding: const EdgeInsets.all(10),
                              //   decoration: const BoxDecoration(
                              //     color: MyColors.grayE6,
                              //     borderRadius: BorderRadius.only(
                              //       topLeft: Radius.circular(12),
                              //       topRight: Radius.circular(12),
                              //     ),
                              //   ),
                              //   child: Text(
                              //     role == "connector"
                              //         ? "Aadhaar card details"
                              //         : "Company details",
                              //     style: MyTexts.medium13.copyWith(color: MyColors.gray2E),
                              //   ),
                              // ),

                              if(role != "connector")
                              /// ✅ Row 1 — Aadhaar / Company Name
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                child: Row(
                                  children: [
                                    Icon(
                                      role == "connector"
                                          ? Icons.credit_card_outlined
                                          : Icons.business_outlined,
                                      size: 18,
                                      color: Colors.grey.shade800,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      role == "connector" ? "Aadhaar number" : "Company Name",
                                      style: MyTexts.regular13.copyWith(
                                        color: Colors.grey.shade800,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade100, // ✅ grey bg
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          role == "connector"
                                              ? controller.aadhaarController.text
                                              : controller.detailsGST.value.gstDetails?.tradeName ??
                                                    "",
                                          style: MyTexts.regular13.copyWith(color: Colors.black87),
                                          textAlign: TextAlign.start,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if(role != "connector")
                              /// ✅ Divider
                              Divider(height: 1, thickness: 1, color: Colors.grey.shade200),
                              if(role != "connector")
                              /// ✅ Row 2 — Address / Location
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      size: 18,
                                      color: Colors.grey.shade800,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      "Location",
                                      style: MyTexts.regular13.copyWith(
                                        color: Colors.grey.shade800,
                                      ),
                                    ),
                                    const SizedBox(width: 40),
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade100, // ✅ grey bg
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          role == "connector"
                                              ? controller
                                                        .detailsAadhar
                                                        .value
                                                        .aadharDetails
                                                        ?.address ??
                                                    ""
                                              : controller.detailsGST.value.gstDetails?.address ??
                                                    "",
                                          style: MyTexts.regular13.copyWith(color: Colors.black87),
                                          textAlign: TextAlign.end,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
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
                      if(role != "connector")
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),

            /// CONTINUE BUTTON
            if (role == "partner" && !controller.isGSTValid.value) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Row(
                  children: [
                    /// ✅ Edit Info Button
                    // Expanded(
                    //   child: GestureDetector(
                    //     onTap: () {
                    //       controller.isGSTValid.value = false;
                    //       controller.isVerified.value = false;
                    //       controller.gstController.clear();
                    //       controller.aadhaarController.clear();
                    //     },
                    //     child: Container(
                    //       height: 52,
                    //       decoration: BoxDecoration(
                    //         color: Colors.white,
                    //         borderRadius: BorderRadius.circular(12),
                    //         border: Border.all(color: MyColors.primary, width: 1.5),
                    //       ),
                    //       child: Center(
                    //         child: Text(
                    //           "Edit Info",
                    //           style: MyTexts.medium16.copyWith(
                    //             color: MyColors.primary,
                    //             fontWeight: FontWeight.w600,
                    //           ),
                    //         ),
                    //       ),
                    //     ),
                    //   ),
                    // ),
                    const SizedBox(width: 12),

                    /// ✅ Continue Button
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (!formKey.currentState!.validate()) return;
                          if (!controller.isGSTValid.value || !controller.isVerified.value) {
                            SnackBars.errorSnackBar(content: "Please verify details first");
                            return;
                          }
                          Get.bottomSheet(
                            SetPasswordBottomSheet(),
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                          );
                        },
                        child: Container(
                          height: 52,
                          decoration: BoxDecoration(
                            color: MyColors.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              "Continue",
                              style: MyTexts.medium16.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ]
            else ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: RoundedButton(
                  buttonName: 'Continue',
                  onTap: () async {
                    if (!formKey.currentState!.validate()) return;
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
                      controller.showBottomSheet();
                    }
                    if (controller.isGSTValid.value) {
                      Get.bottomSheet(
                        SetPasswordBottomSheet(),
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                      );
                    } else {
                      SnackBars.errorSnackBar(content: "Please verify details first");
                    }
                  },
                ),
              ),
            ],
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                text: "By continuing you agree to our ",
                style: MyTexts.regular13.copyWith(color: Colors.grey.shade800),
                children: [
                  TextSpan(
                    text: "Terms & Conditions",
                    style: MyTexts.regular13.copyWith(
                      color: MyColors.primary, // ✅
                    ),
                  ),
                  TextSpan(
                    text: " and ",
                    style: MyTexts.regular13.copyWith(color: Colors.grey.shade800),
                  ),
                  TextSpan(
                    text: "Privacy Policy",
                    style: MyTexts.regular13.copyWith(
                      color: MyColors.primary, // ✅
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

// class SignUpMoreDetailsView extends GetView<SignUpRoleController> {
//   SignUpMoreDetailsView({super.key});
//
//   final formKey = GlobalKey<FormState>();
//   final role = myPref.getRole();
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: hideKeyboard,
//       child: Scaffold(
//         backgroundColor: Colors.white,
//         body: Stack(
//           children: [
//             Container(
//               decoration: const BoxDecoration(
//                 image: DecorationImage(image: AssetImage(Asset.loginBg), fit: BoxFit.cover),
//               ),
//             ),
//             SafeArea(
//               child: Column(
//                 children: [
//                   CommonAppBar(
//                     backgroundColor: Colors.transparent,
//                     title: const Text("Sign up"),
//                     isCenter: false,
//                     leading: GestureDetector(
//                       onTap: () {
//                         Get.back();
//                       },
//                       child: const Padding(
//                         padding: EdgeInsets.zero,
//                         child: Icon(Icons.arrow_back_ios_new_sharp, color: Colors.black, size: 20),
//                       ),
//                     ),
//                   ),
//                   Expanded(
//                     child: SingleChildScrollView(
//                       child: Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 16),
//                         child: Form(
//                           key: formKey,
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 'Enter your Details',
//                                 style: MyTexts.medium20.copyWith(color: MyColors.primary),
//                               ),
//                               // SizedBox(height: 2.h),
//                               // CommonTextField(
//                               //   isRed: true,
//                               //   headerText: "First Name",
//                               //   hintText: "Enter your first name",
//                               //   controller: controller.firstNameController,
//                               //   autofillHints: const [AutofillHints.givenName],
//                               //   inputFormatters: [
//                               //     LengthLimitingTextInputFormatter(30),
//                               //     NameInputFormatter(),
//                               //   ],
//                               //   validator: (value) =>
//                               //       validateName(value, fieldName: "first name"),
//                               // ),
//
//                               // SizedBox(height: 1.8.h),
//
//                               // CommonTextField(
//                               //   headerText: "Last Name",
//                               //   isRed: true,
//
//                               //   hintText: "Enter your last name",
//                               //   controller: controller.lastNameController,
//                               //   autofillHints: const [AutofillHints.familyName],
//                               //   inputFormatters: [
//                               //     LengthLimitingTextInputFormatter(30),
//                               //     NameInputFormatter(),
//                               //   ],
//                               //   validator: (value) =>
//                               //       validateName(value, fieldName: "last name"),
//                               // ),
//                               // SizedBox(height: 1.8.h),
//
//                               /*Focus(
//                                 onFocusChange: (hasFocus) {
//                                   if (!hasFocus) {
//                                     final email = controller.emailController.text;
//                                     // Only validate availability if format is valid
//                                     final formatError = Validate.validateEmail(
//                                       email,
//                                     );
//                                     if (formatError == null) {
//                                       controller.validateEmailAvailability(email);
//                                     } else {
//                                       // Format error - clear API error, validator will show format error
//                                       controller.emailError.value = "";
//                                     }
//                                   }
//                                 },
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     CommonTextField(
//                                       headerText: "Email ID",
//                                       hintText: "Enter your email address",
//                                       isRed: true,
//
//                                       controller: controller.emailController,
//                                       keyboardType: TextInputType.emailAddress,
//                                       autofillHints: const [AutofillHints.email],
//                                       inputFormatters: [
//                                         LengthLimitingTextInputFormatter(254),
//                                         EmailInputFormatter(),
//                                       ],
//                                       validator: (value) =>
//                                           Validate.validateEmail(value),
//                                       onChange: (value) {
//                                         controller.emailError.value = "";
//                                       },
//                                       onFieldSubmitted: (value) {
//                                         if (value != null) {
//                                           // Only validate availability if format is valid
//                                           final formatError =
//                                               Validate.validateEmail(value);
//                                           if (formatError == null) {
//                                             controller.validateEmailAvailability(
//                                               value,
//                                             );
//                                           } else {
//                                             // Format error - clear API error, validator will show format error
//                                             controller.emailError.value = "";
//                                           }
//                                         }
//                                       },
//                                     ),
//                                     Obx(() {
//                                       if (controller
//                                           .emailError
//                                           .value
//                                           .isNotEmpty) {
//                                         return Padding(
//                                           padding: const EdgeInsets.only(
//                                             top: 8.0,
//                                           ),
//                                           child: Text(
//                                             controller.emailError.value,
//                                             style: MyTexts.medium13.copyWith(
//                                               color: MyColors.red33,
//                                             ),
//                                           ),
//                                         );
//                                       }
//                                       return const SizedBox.shrink();
//                                     }),
//                                   ],
//                                 ),
//                               ),*/
//                               SizedBox(height: 1.8.h),
//
//                               //Get.find<SignUpRoleController>()
//                               //.selectedRoleName
//                               //.value;
//                               if (role == "connector") ...{
//                                 CommonTextField(
//                                   headerText: "Aadhaar card",
//                                   hintText: "Enter your Aadhaar card",
//                                   controller: controller.aadhaarController,
//                                   suffixPadding: 0,
//                                   isRed: true,
//                                   suffixIcon: GestureDetector(
//                                     onTap: () async {
//                                       final value = controller.aadhaarController.text.trim();
//                                       if (value.isEmpty) {
//                                         SnackBars.errorSnackBar(
//                                           content: "Please enter Aadhaar number",
//                                         );
//                                         controller.isVerified.value = false;
//                                         return;
//                                       } else if (value.length != 12) {
//                                         SnackBars.errorSnackBar(
//                                           content: "Aadhaar number must be exactly 12 digits",
//                                         );
//                                         controller.isVerified.value = false;
//                                         return;
//                                       }
//                                       controller.isVerified.value = true;
//                                       SnackBars.successSnackBar(
//                                         content: "Aadhaar validated successfully!",
//                                       );
//                                       await controller.sendOTPAadhar();
//                                       if (controller.otpSend.value) {
//                                         controller.showBottomSheet();
//                                       }
//                                       //await controller.sendOTPAadhar();
//                                     },
//                                     child: Container(
//                                       width: 100,
//                                       decoration: const BoxDecoration(
//                                         color: MyColors.primary,
//                                         borderRadius: BorderRadius.only(
//                                           topRight: Radius.circular(12),
//                                           bottomRight: Radius.circular(12),
//                                         ),
//                                       ),
//                                       child: Center(
//                                         child: Text(
//                                           "Verify",
//                                           style: MyTexts.medium16.copyWith(color: Colors.white),
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                   validator: (value) {
//                                     if (value == null || value.trim().isEmpty) {
//                                       return "Please enter Aadhaar number";
//                                     }
//                                     if (value.trim().length != 12) {
//                                       return "Aadhaar number must be exactly 12 digits";
//                                     }
//                                     return null;
//                                   },
//                                   inputFormatters: [
//                                     FilteringTextInputFormatter.digitsOnly,
//                                     LengthLimitingTextInputFormatter(12),
//                                   ],
//                                 ),
//                               } else ...{
//                                 CommonTextField(
//                                   headerText: "GSTIN",
//                                   hintText: "Enter your GSTIN number",
//                                   controller: controller.gstController,
//                                   isRed: true,
//                                   suffixPadding: 0,
//                                   suffixIcon: GestureDetector(
//                                     onTap: () async {
//                                       await controller.validateGSTAvailability();
//                                       await controller.verifyGSTDetails();
//                                     },
//                                     child: Container(
//                                       width: 100,
//                                       decoration: const BoxDecoration(
//                                         color: MyColors.primary,
//                                         borderRadius: BorderRadius.only(
//                                           topRight: Radius.circular(12),
//                                           bottomRight: Radius.circular(12),
//                                         ),
//                                       ),
//                                       child: Center(
//                                         child: Text(
//                                           "Verify",
//                                           style: MyTexts.medium16.copyWith(color: Colors.white),
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                   validator: (value) {
//                                     if (value == null || value.trim().isEmpty) {
//                                       return "Please enter GSTIN number";
//                                     }
//                                     if (value.trim().length != 15) {
//                                       return "GSTIN number must be exactly 15 characters";
//                                     }
//                                     if (!RegExp(
//                                       r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}[Z]{1}[0-9A-Z]{1}$',
//                                     ).hasMatch(value.trim())) {
//                                       return "Please enter a valid GSTIN number";
//                                     }
//                                     return null;
//                                   },
//                                   inputFormatters: [
//                                     UpperCaseTextFormatter(),
//                                     LengthLimitingTextInputFormatter(15),
//                                   ],
//                                 ),
//                               },
//
//                               SizedBox(height: 2.h),
//                               Obx(() {
//                                 if (!controller.isVerified.value || !controller.isGSTValid.value) {
//                                   return const SizedBox.shrink();
//                                 }
//                                 return Container(
//                                   width: double.infinity,
//                                   decoration: BoxDecoration(
//                                     borderRadius: BorderRadius.circular(12),
//                                     border: Border.all(color: MyColors.grayE6),
//                                   ),
//                                   child: Column(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Container(
//                                         padding: const EdgeInsets.symmetric(
//                                           horizontal: 12,
//                                           vertical: 8,
//                                         ),
//                                         decoration: const BoxDecoration(
//                                           color: MyColors.grayE6,
//                                           borderRadius: BorderRadius.only(
//                                             topRight: Radius.circular(12),
//                                             topLeft: Radius.circular(12),
//                                           ),
//                                         ),
//                                         child: Align(
//                                           alignment: AlignmentGeometry.topLeft,
//                                           child: Text(
//                                             myPref.getRole() == "connector"
//                                                 ? "Aadhaar card details"
//                                                 : "Company details",
//                                             style: MyTexts.medium13.copyWith(color: MyColors.gray2E),
//                                           ),
//                                         ),
//                                       ),
//                                       Padding(
//                                         padding: const EdgeInsets.all(12.0),
//                                         child: Column(
//                                           crossAxisAlignment: CrossAxisAlignment.start,
//                                           children: [
//                                             if (myPref.getRole() == "connector") ...[
//                                               Text(
//                                                 "Aadhaar number ",
//                                                 style: MyTexts.medium13.copyWith(
//                                                   color: MyColors.dustyGray,
//                                                 ),
//                                               ),
//                                               const Gap(4),
//                                               Text(
//                                                 controller.aadhaarController.text,
//                                                 style: MyTexts.medium16.copyWith(
//                                                   color: MyColors.black,
//                                                 ),
//                                               ),
//                                             ] else ...[
//                                               Text(
//                                                 "Company name ",
//                                                 style: MyTexts.medium13.copyWith(
//                                                   color: MyColors.dustyGray,
//                                                 ),
//                                               ),
//                                               const Gap(4),
//                                               Text(
//                                                 controller.detailsGST.value.gstDetails?.tradeName ??
//                                                     "XYZ Company",
//                                                 style: MyTexts.medium16.copyWith(
//                                                   color: MyColors.black,
//                                                 ),
//                                               ),
//                                             ],
//                                             const Gap(12),
//                                             Text(
//                                               "Address",
//                                               style: MyTexts.medium13.copyWith(
//                                                 color: MyColors.dustyGray,
//                                               ),
//                                             ),
//                                             const Gap(4),
//                                             Text(
//                                               myPref.getRole() == "connector"
//                                                   ? controller
//                                                             .detailsAadhar
//                                                             .value
//                                                             .aadharDetails
//                                                             ?.address ??
//                                                         "Flat No. 305, Block B, Prestige Lakeview Apartment"
//                                                   : controller.detailsGST.value.gstDetails?.address ??
//                                                         "Flat No. 305, Block B, Prestige Lakeview Apartments",
//                                               style: MyTexts.medium16.copyWith(color: MyColors.black),
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 );
//                               }),
//                               SizedBox(height: 2.h),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//         bottomNavigationBar: Padding(
//           padding: const EdgeInsets.all(24.0),
//           child: RoundedButton(
//             buttonName: 'Continue',
//             onTap: () async {
//               if (!formKey.currentState!.validate()) return;
//               if (controller.isGSTValid.value) {
//                 Get.toNamed(
//                   Routes.SIGN_UP_PASSWORD,
//                   arguments: {
//                     'firstName': controller.firstNameController.text.trim(),
//                     'lastName': controller.lastNameController.text.trim(),
//                   },
//                 );
//               } else {
//                 SnackBars.errorSnackBar(content: 'Please verify the GST first');
//               }
//
//               /*await controller.validateEmailAvailability(
//                 controller.emailController.text,
//               );
//
//               if (controller.emailError.value.isNotEmpty) {
//                 SnackBars.errorSnackBar(content: controller.emailError.value);
//                 return;
//               }*/
//
//               hideKeyboard();
//
//               /*  if (controller.isVerified.value) {
//                 FocusManager.instance.primaryFocus?.unfocus();
//                 controller.openPhoneNumberBottomSheet();
//               } else {
//                 final String text = myPref.getRole() == "connector"
//                     ? "aadhaar number first"
//                     : "GSTIN number";
//                 SnackBars.errorSnackBar(content: "Please verify $text");
//               } */
//             },
//           ),
//         ),
//       ),
//     );
//   }
// }
