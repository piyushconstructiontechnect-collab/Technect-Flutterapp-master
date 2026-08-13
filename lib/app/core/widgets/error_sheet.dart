import 'dart:developer';
import 'package:construction_technect/app/core/utils/imports.dart';

/// Shows an error message as a toast/snackbar at the top of the screen.
/// Replaces the old bottom-sheet modal so errors are non-blocking.
void showErrorSheet(String errorText, {Function()? onTap}) {
  // Strip any internal exception prefixes to show only the clean API message
  final String message = _extractCleanMessage(errorText);

  if (Get.context == null) {
     log("❌ Skipping snackbar: Get.context is null (No Overlay)");
     return;
  }

  Get.snackbar(
    'Error',
    message,
    snackPosition: SnackPosition.TOP,
    backgroundColor: MyColors.red.withValues(alpha: 0.92),
    colorText: MyColors.white,
    icon: const Icon(Icons.error_outline, color: Colors.white),
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    borderRadius: 10,
    duration: const Duration(seconds: 4),
    isDismissible: true,
    forwardAnimationCurve: Curves.easeOutBack,
    reverseAnimationCurve: Curves.easeIn,
    // Add check to ensure it doesn't try to show if overlay is missing
  );
}

/// Strips internal wrapper prefixes like "Exception: ...", "Unexpected error: ..."
/// and "Error During Communication: ..." to surface only the meaningful message.
String _extractCleanMessage(String raw) {
  String msg = raw.trim();

  // Remove common Dart/Flutter exception wrappers
  const prefixes = [
    'Exception: Error in getting Merchant Profile: Error During Communication: Unexpected error: ',
    'Exception: Error During Communication: Unexpected error: ',
    'Error During Communication: Unexpected error: ',
    'Exception: Unexpected error: ',
    'FetchDataException: Unexpected error: ',
    'Unexpected error: ',
    'Exception: ',
    'BadRequestException: ',
    'UnauthorisedException: ',
    'FetchDataException: ',
  ];

  for (final prefix in prefixes) {
    if (msg.startsWith(prefix)) {
      msg = msg.substring(prefix.length).trim();
    }
  }

  return msg;
}
