import "dart:developer";

import 'package:construction_technect/app/core/utils/app_validate.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/widgets/commom_phone_field.dart';
import 'package:construction_technect/app/core/widgets/common_dropdown.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/SignUpService/sign_up_service.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/controllers/sign_up_details_controller.dart';
import 'package:flutter/gestures.dart';

class SignUpDetailsView extends StatefulWidget {
  const SignUpDetailsView({super.key});

  @override
  State<SignUpDetailsView> createState() => _SignUpDetailsViewState();
}

class _SignUpDetailsViewState extends State<SignUpDetailsView>
    with SingleTickerProviderStateMixin {
  late SignUpDetailsController controller;
  late MainSignUpService _mainSignUpService;
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  final formKey = GlobalKey<FormState>();
  final RxBool showOtpSection = false.obs;

  @override
  void initState() {
    super.initState();
    log("Init state called");

    controller = Get.find<SignUpDetailsController>();
    _mainSignUpService = Get.find<MainSignUpService>();

    // Initialize controllers
    controller.emailController.text = "";
    controller.mobileNumberController.text = "";
    controller.numberError.value = "";
    controller.emailError.value = "";

    // Setup animation for smooth transitions
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _slideAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final topSpacing = keyboardHeight > 0 ? 10.0 : 12.0;

    return WillPopScope(
      onWillPop: () async {
        if (controller.currentStep.value == 2) {
          controller.previousStep();
          return false;
        }
        return true;
      },
      child: Form(
        key: formKey,
        child: GestureDetector(
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, (1 - _slideAnimation.value) * 50),
                child: Opacity(
                  opacity: _slideAnimation.value,
                  child: child,
                ),
              );
            },
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              width: double.maxFinite,
              padding: EdgeInsets.only(
                left: isSmallScreen ? 12 : 16,
                right: isSmallScreen ? 12 : 16,
                top: topSpacing,
                bottom: 8,  // ✅ Minimal padding
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,  // ✅ NEW
                child: Padding(
                  padding: EdgeInsets.only(bottom: 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Drag Handle
                      // SizedBox(height: 25),
                      _buildDragHandle(),
                      const SizedBox(height: 15),

                      // Title
                      _buildTitle(isSmallScreen),

                      const SizedBox(height: 8),
                      Text("Lets start with knowing you better",style: MyTexts.light12.copyWith(color: MyColors.gra54),),

                      // Dynamic Content
                      Obx(() {
                        return AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          transitionBuilder: (child, animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: ScaleTransition(
                                scale: animation,
                                child: child,
                              ),
                            );
                          },
                          child: controller.currentStep.value == 1
                              ? _buildBasicInfoForm(screenHeight, isSmallScreen)
                              : _buildContactInfoForm(context, screenHeight, isSmallScreen),
                        );
                      }),

                      const SizedBox(height: 16),

                      // Submit Button
                      _buildSubmitButton(context, screenWidth, isSmallScreen),

                      SizedBox(height: screenHeight * 0.015),

                      // Terms and Conditions
                      _buildTermsAndConditions(isSmallScreen),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Build drag handle indicator
  Widget _buildDragHandle() {
    return Container(
      height: 5,
      width: 50,
      decoration: BoxDecoration(
        color: Colors.grey,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  /// Build responsive title
  Widget _buildTitle(bool isSmallScreen) {
    return Obx(() {
      return Text(
        controller.currentStep.value == 1 ? "Sign up " : "Sign Up",
        style: isSmallScreen
            ? MyTexts.medium14.copyWith(fontWeight: FontWeight.bold)
            : MyTexts.medium16.copyWith(fontWeight: FontWeight.bold),
      );
    });
  }

  /// Build basic info form
  Widget _buildBasicInfoForm(double screenHeight, bool isSmallScreen) {
    return Column(
      key: const ValueKey('Sign up '),
      children: [
        
        // First Name
        CommonTextField(
          bgColor: Colors.white,
          headerText: "First Name",
          hintText: "Enter your first name",
          controller: controller.firstNameController,
          keyboardType: TextInputType.name,
          textCapitalization: TextCapitalization.words,
          isRed: true,
          validator: (value) =>
              Validate.validateName(value, fieldName: "first name"),
        ),
        SizedBox(height: screenHeight * 0.015),

        // Last Name
        CommonTextField(
          bgColor: Colors.white,
          headerText: "Last Name",
          hintText: "Enter your last name",
          controller: controller.lastNameController,
          keyboardType: TextInputType.name,
          textCapitalization: TextCapitalization.words,
          isRed: true,
          validator: (value) =>
              Validate.validateName(value, fieldName: "last name"),
        ),
        SizedBox(height: screenHeight * 0.015),

        // Designation Dropdown
        CommonDropdown<String>(
          headerText: "What's your Designation",
          hintText: "Select designation",
          items: controller.designationOptions,
          selectedValue: controller.selectedDesignation,
          itemLabel: (item) => item,
          onChanged: (value) {
            if (value != 'Others') {
              controller.designationController.text = value ?? "";
            } else {
              controller.designationController.clear();
            }
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return "Please select Designation";
            }
            return null;
          },
        ),

        // Conditional Other Designation Field
        Obx(() {
          return AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: controller.selectedDesignation.value == 'Others'
                ? Column(
              children: [
                SizedBox(height: screenHeight * 0.015),
                CommonTextField(
                  hintText: "Enter designation",
                  isRed: true,
                  controller: controller.designationController,
                  focusNode: FocusNode(),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please enter Designation";
                    }
                    return null;
                  },
                ),
              ],
            )
                : const SizedBox(height: 0),
          );
        }),
      ],
    );
  }

  /// Build contact info form
  Widget _buildContactInfoForm(
      BuildContext context,
      double screenHeight,
      bool isSmallScreen,
      ) {
    return Column(
      key: const ValueKey('contact_info'),
      children: [
        // Phone Number Field
        Focus(
          onFocusChange: (hasFocus) {
            if (!hasFocus) {
              final number = controller.mobileNumberController.text;
              if (number.isNotEmpty) {
                controller.validateNumberAvailability(number);
              }
            }
          },
          child: CommonPhoneField(
            headerText: "Enter Phone Number",
            style: MyTexts.medium14.copyWith(
              color: MyColors.gra54,
              fontFamily: MyTexts.SpaceGrotesk,
            ),
            controller: controller.mobileNumberController,
            focusNode: FocusNode(),
            isValid: controller.isValid,
            customErrorMessage: controller.numberError,
            onTap: () async {
              await controller.getPhoneNumber();
            },
            onCountryCodeChanged: (code) {
              controller.countryCode.value = code;
            },
            onSubmitted: (val) {
              FocusScope.of(context)
                  .requestFocus(controller.emailFocusNode);
            },
          ),
        ),
        SizedBox(height: screenHeight * 0.018),

        // Email Field
        Focus(
          onFocusChange: (hasFocus) {
            if (!hasFocus) {
              final email = controller.emailController.text;
              if (email.isNotEmpty) {
                controller.validateEmailAvailability(email);
              }
            }
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CommonTextField(
                headerText: "Enter Email ID",
                hintText: "Enter your email id",
                controller: controller.emailController,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                bgColor: Colors.white,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(254),
                  EmailInputFormatter(),
                ],
                validator: (value) => Validate.validateEmail(value),
                onChange: (value) {
                  controller.emailError.value = "";
                },
                onFieldSubmitted: (value) {
                  if (value != null) {
                    final formatError = Validate.validateEmail(value);
                    if (formatError == null) {
                      controller.validateEmailAvailability(value);
                    }
                  }
                },
              ),

              // Error Message with Animation
              Obx(() {
                return AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  child: controller.emailError.value.isNotEmpty
                      ? Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      controller.emailError.value,
                      style: MyTexts.medium13
                          .copyWith(color: MyColors.red33),
                    ),
                  )
                      : const SizedBox.shrink(),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  /// Build submit button with loading state
  Widget _buildSubmitButton(
      BuildContext context,
      double screenWidth,
      bool isSmallScreen,
      ) {
    return SizedBox(
      width: double.maxFinite,
      child: Obx(() {
        final isLoading = controller.isLoading.value ?? false;
        final buttonName =
        controller.currentStep.value == 1 ? 'Continue' : 'Sign Up';

        return AnimatedOpacity(
          opacity: isLoading ? 0.6 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: RoundedButton(
            buttonName: isLoading
                ? (controller.currentStep.value == 1
                ? 'Continuing...'
                : 'Signing Up...')
                : buttonName,
            onTap: isLoading ? null : () => _handleSubmit(context),
          ),
        );
      }),
    );
  }

  /// Build terms and conditions section
  Widget _buildTermsAndConditions(bool isSmallScreen) {
    return Center(
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          text: 'By continuing, you agree to our ',
          style: isSmallScreen
              ? MyTexts.medium12.copyWith(color: MyColors.gra54)
              : MyTexts.medium12.copyWith(color: MyColors.gra54),
          children: [
            TextSpan(
              text: 'Terms & Conditions',
              style: isSmallScreen
                  ? MyTexts.medium12.copyWith(
                color: MyColors.primary,
                decoration: TextDecoration.underline,
              )
                  : MyTexts.medium12.copyWith(
                color: MyColors.primary,
                decoration: TextDecoration.underline,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () => Get.toNamed(Routes.TERMS_CONDITION),
            ),
            TextSpan(
              text: ' and ',
              style: isSmallScreen
                  ? MyTexts.medium12.copyWith(color: MyColors.gra54)
                  : MyTexts.medium12.copyWith(color: MyColors.gra54),
            ),
            TextSpan(
              text: 'Privacy Policy',
              style: isSmallScreen
                  ? MyTexts.medium12.copyWith(
                color: MyColors.primary,
                decoration: TextDecoration.underline,
              )
                  : MyTexts.medium12.copyWith(
                color: MyColors.primary,
                decoration: TextDecoration.underline,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () => Get.toNamed(Routes.PRIVACY_POLICY),
            ),
          ],
        ),
      ),
    );
  }

  /// Handle form submission
  Future<void> _handleSubmit(BuildContext context) async {
    if (controller.currentStep.value == 1) {
      // Basic Info Step
      if (formKey.currentState!.validate()) {
        controller.nextStep();
        // Trigger animation
        _animationController.reset();
        _animationController.forward();
      }
    } else {
      // Contact Info Step
      // Validate email first
      await controller.validateEmailAvailability(controller.emailController.text);

      if (controller.emailError.value.isNotEmpty) {
        SnackBars.errorSnackBar(content: controller.emailError.value);
        return;
      }

      controller.isValid.value = -1;
      controller.numberError.value = "";

      final mobileNumber = controller.mobileNumberController.text.trim();
      final mobileError = await Validate.validateMobileNumberAsync(
        mobileNumber,
        countryCode: controller.countryCode.value,
      );

      if (mobileError != null && mobileError.isNotEmpty) {
        controller.numberError.value = mobileError;
        controller.isValid.value = 1;
      }

      if (!formKey.currentState!.validate() || (mobileError != null && mobileError.isNotEmpty)) {
        return;
      }

      hideKeyboard();

      if (formKey.currentState!.validate()) {
        // Save basic info to preferences
        myPref.setFirstName(controller.firstNameController.text.trim());
        myPref.setLastName(controller.lastNameController.text.trim());
        myPref.setDesignation(controller.designationController.text.trim());

        controller.resetOtpState();

        // Show loading state
        controller.isLoading.value = true;

        try {
          await _mainSignUpService.tempSignUp(
            mobileNumber,
            controller.emailController.text.trim(),
            controller.countryCode.value.trim(),
          );
          controller.isLoading.value = false;
        } catch (e) {
          controller.isLoading.value = false;
          log("Error during sign up: $e");
          SnackBars.errorSnackBar(content: "Sign up failed. Please try again.");
        }
      }
    }
  }
}