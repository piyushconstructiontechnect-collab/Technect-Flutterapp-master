import 'package:construction_technect/app/core/utils/imports.dart';

class BottomController extends GetxController {
  final isBottomSheetOpen = false.obs;
  final currentIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    debugPrint("🚀 BottomController initialized: $hashCode");

    // Land guest users on index 1 (Marketplace)
    if (Get.find<CommonController>().isGuestMode.value) {
      currentIndex.value = 1;
    }

    final args = Get.arguments;
    if (args is Map<String, dynamic> && args.containsKey('index')) {
      currentIndex.value = args['index'] as int;
    }
  }

  @override
  void onClose() {
    debugPrint("🛑 BottomController closed: $hashCode");
    super.onClose();
  }
}
