import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ResetController extends GetxController {
  // Phone input controller
  final mobileNumberController = TextEditingController();

  // Focus nodes (optional)
  final phoneFocusNode = FocusNode();
  final emailFocusNode = FocusNode();

  // Country code
  final countryCode = "+91".obs;

  /// isValid: 0 = normal, 1 = error
  final isValid = 0.obs; // RxInt required by CommonPhoneField

  /// Error message
  final numberError = "".obs; // RxString required by CommonPhoneField

  /// Validate phone number
  void validatePhone() {
    final phone = mobileNumberController.text.trim();

    if (phone.isEmpty) {
      isValid.value = 1; // error
      numberError.value = "Phone number is required";
    } else if (phone.length < 10) {
      isValid.value = 1; // error
      numberError.value = "Enter valid phone number";
    } else {
      isValid.value = 0; // valid
      numberError.value = "";
      Get.back(); // close bottom sheet
      Get.snackbar("Success", "Phone number: ${countryCode.value} $phone");
    }
  }

  /// Optional: country code picker click
  Future<void> getPhoneNumber() async {
    // Your autofill or any logic
  }

  @override
  void onClose() {
    mobileNumberController.dispose();
    phoneFocusNode.dispose();
    emailFocusNode.dispose();
    super.onClose();
  }
}
