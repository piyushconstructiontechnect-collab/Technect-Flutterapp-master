import 'package:construction_technect/app/core/utils/imports.dart';

class SnackBars {
  ///
  /// Error SnackBar
  ///
  static SnackbarController errorSnackBar({required String content, int? time}) {
    return Get.rawSnackbar(
      message: content.isNotEmpty ? content : "An error occurred",
      backgroundColor: Colors.red.withValues(alpha: 0.8),
      margin: const EdgeInsets.all(15),
      borderRadius: 10,
      duration: Duration(seconds: time ?? 3),
      snackPosition: SnackPosition.TOP,
    );
  }

  ///
  /// Success SnackBar
  ///
  static void successSnackBar({required String content, int? time}) {
    Get.rawSnackbar(
      message: content.isNotEmpty ? content : "Success",
      backgroundColor: Colors.green.withValues(alpha: 0.8),
      margin: const EdgeInsets.all(15),
      borderRadius: 10,
      duration: Duration(seconds: time ?? 3),
      snackPosition: SnackPosition.TOP,
    );
  }

  ///
  /// Info SnackBar
  ///
  static SnackbarController infoSnackBar({required String content, int? time}) {
    return Get.rawSnackbar(
      message: content.isNotEmpty ? content : "Info",
      backgroundColor: MyColors.primary.withValues(alpha: 0.8),
      margin: const EdgeInsets.all(15),
      borderRadius: 10,
      duration: Duration(seconds: time ?? 3),
      snackPosition: SnackPosition.TOP,
    );
  }
}
