import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/CRM/dashboard/mainDashboard/controller/crm_dashboard_controller.dart';

class CrmLeadDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CRMDashboardController>(() => CRMDashboardController());
  }
}
