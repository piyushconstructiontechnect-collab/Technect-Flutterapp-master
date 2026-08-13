import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/controller/connector_home_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Connection/controllers/connection_inbox_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/QuickAccess/settings/controller/setting_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/dashboard/dashbaord_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/bottom/controllers/bottom_controller.dart';
import 'package:get/get.dart';

class BottomBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<BottomController>(BottomController(), permanent: true);
    Get.lazyPut<DashBoardController>(() => DashBoardController());
    Get.lazyPut<ConnectorHomeController>(() => ConnectorHomeController());
    Get.lazyPut<ConnectionInboxController>(() => ConnectionInboxController());
    Get.lazyPut<SettingController>(() => SettingController());
  }
}
