import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/QuickAccess/Invetory/InventoryDetail/controllers/inventory_detail_controller.dart';
import 'package:get/get.dart';

class InventoryDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<InventoryDetailController>(() => InventoryDetailController());
  }
}
