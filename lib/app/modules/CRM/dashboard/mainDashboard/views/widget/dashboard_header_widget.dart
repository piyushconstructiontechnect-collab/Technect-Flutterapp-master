import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/CRM/dashboard/mainDashboard/controller/crm_dashboard_controller.dart';
import 'package:construction_technect/app/modules/CRM/dashboard/mainDashboard/views/widget/header_icon_widget.dart';

class DashboardHeaderWidget extends GetView<CRMDashboardController> {
  const DashboardHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final dash = Get.find<CommonController>();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.toNamed(Routes.ACCOUNT),
            behavior: HitTestBehavior.translucent,
            child: Obx(() {
              return dash.userImage.isEmpty
                  ? const Icon(
                      Icons.account_circle_sharp,
                      color: MyColors.primary,
                      size: 30,
                    )
                  : ClipOval(
                      child: getImageView(
                        finalUrl: dash.userImage,
                        fit: BoxFit.cover,
                      ),
                    );
            }),
          ),
          const Gap(15),
          Obx(() => Text(dash.userName.capitalizeFirst, style: MyTexts.medium18)),
          const Gap(18),
          const Spacer(),
          Obx(
            () => HeaderIconWidget(
              icon: Asset.chat,
              count: controller.chatNotificationCount.value,
              onTap: () => Get.toNamed(Routes.All_CHAT_LIST),
            ),
          ),
          const Gap(12),
          Obx(
            () => HeaderIconWidget(
              icon: Asset.notification,
              count: controller.alertNotificationCount.value,
              onTap: () => Get.toNamed(Routes.NEWS),
              isAlert: true,
            ),
          ),
          const Gap(12),
          Obx(
            () => HeaderIconWidget(
              icon: Asset.notification,
              count: controller.bellNotificationCount.value,
              onTap: () => Get.toNamed(Routes.NOTIFICATIONS),
            ),
          ),
        ],
      ),
    );
  }
}
