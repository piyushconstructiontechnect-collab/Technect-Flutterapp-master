import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/controller/main_home_controller.dart';
import 'package:get/get.dart';

class AddProductBinding extends Bindings {
  @override
  void dependencies() {
    final mainController = Get.find<MainHomeController>();
    if (Get.arguments != null &&
        Get.arguments['isEdit'] == true &&
        Get.arguments['product'] != null) {
      if (Get.arguments['inventoryType'] != null) {
        mainController.selectedInventoryType.value =
            Get.arguments['inventoryType'];
      }
      mainController.initializeEditMode(Get.arguments['product']);
      mainController.fetchAddresses(forceRefresh: true);
    } else {
      mainController.clearProductData();
      final type = Get.arguments?['inventoryType'] ?? 'material';
      mainController.updateInventoryType(type);
      mainController.fetchAddresses(forceRefresh: true);
    }
  }
}

class AddGenericBinding extends Bindings {
  @override
  void dependencies() {
    final mainController = Get.find<MainHomeController>();
    if (Get.arguments != null &&
        Get.arguments['isEdit'] == true &&
        Get.arguments['product'] != null) {
      if (Get.arguments['inventoryType'] != null) {
        mainController.selectedInventoryType.value =
            Get.arguments['inventoryType'];
      }
      mainController.initializeEditMode(Get.arguments['product']);
      mainController.fetchAddresses(forceRefresh: true);
    } else {
      mainController.clearProductData();
      final type = Get.arguments?['inventoryType'] ?? 'material';
      mainController.updateInventoryType(type);
      mainController.fetchAddresses(forceRefresh: true);
    }
  }
}
