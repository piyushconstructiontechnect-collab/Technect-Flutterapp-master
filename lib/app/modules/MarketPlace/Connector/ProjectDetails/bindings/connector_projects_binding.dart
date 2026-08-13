import 'package:construction_technect/app/modules/MarketPlace/Connector/ProjectDetails/controllers/edit_product_controller.dart';
import 'package:get/get.dart';

class ConnectorProjectsBinding extends Bindings {
  @override
  void dependencies() {
    // Use permanent:true so the same instance is reused when navigating
    // back-and-forth. lazyPut was recreating a fresh controller each time,
    // wiping out any data set by populateEditForm() before the route opened.
    if (!Get.isRegistered<EditProductController>()) {
      Get.put<EditProductController>(EditProductController(), permanent: true);
    }
  }
}
