import 'package:construction_technect/app/core/utils/imports.dart';

class SavedLoginController extends GetxController {
  final isSaved = false.obs;

  @override
  void onInit() {
    super.onInit();
    isSaved.value = myPref.isRememberMeEnabled();
  }

  void toggle() {
    isSaved.value = !isSaved.value;
    myPref.rememberMe.val = isSaved.value;
  }
}
