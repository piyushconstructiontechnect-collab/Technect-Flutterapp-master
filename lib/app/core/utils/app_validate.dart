import 'package:construction_technect/app/core/utils/email_validation.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/SignUpService/sign_up_service.dart';

class Validate {
  // ==================== Null Validation ====================
  static String? validateNull(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return "Please enter $fieldName";
    }
    return null;
  }

  /// Non-future email validation for TextField validators
  static String? validateEmail(String? email) {
    return EmailValidation.validateEmailFormat(email);
  }

  /// Future email validation for signup
  static Future<String?> validateEmailAsync(String? email) async {
    final formatError = validateEmail(email);
    if (formatError != null) return formatError;

    try {
      MainSignUpService signUpService;
      if (Get.isRegistered<MainSignUpService>()) {
        signUpService = Get.find<MainSignUpService>();
      } else {
        signUpService = Get.put(MainSignUpService());
      }
      final isAvailable = await signUpService.checkEmailAvailability(email!.trim());
      if (!isAvailable) {
        return "This email is already registered";
      }
      return ""; // Valid and available
    } catch (e) {
      return "Error checking email availability";
    }
  }

  // ==================== Name Validation ====================

  /// Validates name format
  static String? validateName(String? value, {String fieldName = "Name"}) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter $fieldName";
    }
    if (value.trim().length < 2) {
      return "$fieldName must be at least 2 characters long";
    }
    // Allow CamelCase and optional spaces/underscores between words; each segment must start with uppercase and contain only letters
    if (!RegExp(r'^[A-Z][a-z]*(?:[ _]?[A-Z][a-z]*)*$').hasMatch(value.trim())) {
      return "$fieldName must have each word start with uppercase and contain only letters";
    }
    return null;
  }

  /// Validates business name format
  static String? validateBusinessName(String? value, {String fieldName = "Name"}) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter $fieldName";
    }
    if (value.trim().length < 2) {
      return "$fieldName must be at least 2 characters long";
    }
    final pattern = RegExp(
      '^(?:'
      r'(?:[A-Z][a-zA-Z0-9]*(?:[&.\-][A-Za-z0-9]+)*)'
      '|(?:of|and|the|for|in|on|at|by|with|to|from)'
      ')'
      '(?:[ _]'
      r'(?:[A-Z][a-zA-Z0-9]*(?:[&.\-][A-Za-z0-9]+)*|(?:of|and|the|for|in|on|at|by|with|to|from))'
      r')*-?$',
    );
    if (!pattern.hasMatch(value.trim())) {
      return "Enter a valid $fieldName (letters/numbers/space/&/.-, common lowercase connectors allowed, optional trailing -)";
    }
    return null;
  }

  // ==================== Mobile Number Validation ====================

  /// Validates Indian mobile number format
  /// Must be exactly 10 digits starting with 6, 7, 8, or 9
  static String? validateIndianMobileNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter mobile number";
    }
    if (value.trim().length != 10) {
      return "Mobile number must be exactly 10 digits";
    }
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(value.trim())) {
      return "Please enter a valid Indian mobile number (starting with 6, 7, 8, or 9)";
    }
    return null;
  }

  static String? validateMobileNumber(String? mobileNumber, {bool isOptional = false}) {
    // Handle null or empty values
    if (mobileNumber == null || mobileNumber.trim().isEmpty) {
      if (isOptional) {
        return null;
      } else {
        return "Please enter mobile number";
      }
    }

    final digits = mobileNumber.trim();

    // Check length (should be 10 digits for Indian numbers)
    if (digits.length < 10) {
      return "Please enter 10 digits.";
    }

    if (digits.length > 10) {
      return "Mobile number must be exactly 10 digits";
    }

    // Check if it's a valid Indian mobile number (starts with 6, 7, 8, or 9)
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(digits)) {
      return "Please enter a valid mobile number (starting with 6-9).";
    }

    // Check if all digits are identical (e.g., 1111111111)
    if (digits.split('').every((digit) => digit == digits[0])) {
      return "Enter a valid mobile number.";
    }

    // Check if all zeros after first digit (e.g., 6000000000)
    if (digits.substring(1).split('').every((digit) => digit == '0')) {
      return "Enter a valid mobile number.";
    }

    return null; // Valid
  }

  /// Future mobile number validation for signup
  static Future<String?> validateMobileNumberAsync(
    String? mobileNumber, {
    String? countryCode,
  }) async {
    final formatError = validateMobileNumber(mobileNumber);
    if (formatError != null) return formatError;

    try {
      MainSignUpService signUpService;
      if (Get.isRegistered<MainSignUpService>()) {
        signUpService = Get.find<MainSignUpService>();
      } else {
        signUpService = Get.put(MainSignUpService());
      }
      final isAvailable = await signUpService.checkPhoneAvailability(
        mobileNumber!.trim(),
      );
      if (isAvailable is String) {
        return isAvailable; // Return specific error message (e.g., account deactivated)
      } else if (isAvailable == false) {
        return "This mobile number is already registered";
      }
      return ""; // Valid and available
    } catch (e) {
      return "Error checking phone availability";
    }
  }

  // ==================== GST Validation ====================
  static String? validateGST(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter GSTIN number";
    }
    if (value.trim().length != 15) {
      return "GSTIN number must be exactly 15 characters";
    }
    if (!RegExp(
      r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}[Z]{1}[0-9A-Z]{1}$',
    ).hasMatch(value.trim())) {
      return "Please enter a valid GSTIN number";
    }
    return null;
  }

  static Future<bool> validateGSTAvailability(String value) async {
    if (value.isEmpty) {
      SnackBars.errorSnackBar(content: "Please enter GSTIN number");
      return false;
    } else if (value.length != 15) {
      SnackBars.errorSnackBar(content: "GSTIN must be exactly 15 characters");
      return false;
    } else if (!RegExp(
      r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}[Z]{1}[0-9A-Z]{1}$',
    ).hasMatch(value)) {
      SnackBars.errorSnackBar(content: "Invalid GSTIN format");
      return false;
    }
    return true;
    // final isAvailable = await SignUpService().checkAvailability(
    //   gstNumber: value,
    // );
    // if (isAvailable) {
    //   SnackBars.successSnackBar(content: "GSTIN verified successfully!");
    //   return true;
    // } else {
    //   SnackBars.errorSnackBar(
    //     content: "User with this GSTIN number already exists",
    //   );
    //   return false;
    // }
  }
}
