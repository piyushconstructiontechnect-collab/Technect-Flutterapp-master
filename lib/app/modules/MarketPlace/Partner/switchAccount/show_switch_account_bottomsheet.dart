import "dart:developer";

import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/switchAccount/switch_account_controller.dart';

Future<void> showSwitchAccountBottomSheet(BuildContext context) async {
  final controller = Get.find<SwitchAccountController>();
  final CommonController commonController = Get.find<CommonController>();

  controller.currentRole.value = myPref.role.val;

  // ✅ Fetch relevant profile data and statuses
  if (!commonController.isGuestMode.value) {
    if (myPref.role.val == "connector") {
      await commonController.fetchProfileDataM();
      controller.hasPartnerAccount.value =
          commonController.profileDataM.value.merchantProfile != null;
      controller.hasConnectorAccount.value =
          commonController.profileDataM.value.connectorProfile != null;
    } else {
      await commonController.fetchProfileData();
      controller.hasPartnerAccount.value =
          commonController.profileData.value.data?.merchantProfile != null;
      controller.hasConnectorAccount.value =
          commonController.profileData.value.data?.connectorProfile != null;
    }
    // Refresh the persona statuses (draft/completed)
    await controller.fetchPersonaProfiles();
  } else {
    // Guest mode bypass
    controller.hasPartnerAccount.value = true;
    controller.hasConnectorAccount.value = true;
    controller.isPartnerProfileComplete.value = true;
  }

  Get.bottomSheet(
    Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Obx(() {
        final isPartnerRole = controller.currentRole.value.toLowerCase() == 'partner';
        final hasPartner = controller.hasPartnerAccount.value;
        final hasConnector = controller.hasConnectorAccount.value;
        final status = controller.partnerStatus.value.toLowerCase();

        String title = '';
        String subtitle = '';
        VoidCallback? onTap;
        IconData? trailingIcon;

        log(
          '🌐 Switch logic | hasPartner: $hasPartner | status: $status | isPartnerRole: $isPartnerRole',
        );

        if (isPartnerRole) {
          // Current: Partner -> Switch to Connector
          if (!hasConnector) {
            title = 'Connector';
            subtitle = 'Add Connector Account';
            trailingIcon = Icons.add;
            onTap = () => controller.addConnectorAccount(context);
          } else {
            title = 'Connector';
            subtitle = 'Switch to Connector';
            onTap = () => controller.switchAccount(context);
          }
        } else {
          // Current: Connector -> Switch to Merchant
          if (!hasPartner) {
            title = 'Merchant';
            subtitle = 'Add Merchant Account';
            trailingIcon = Icons.add;
            onTap = () {
              // If already submitted KYC, just check status and switch.
              if (myPref.getIsGstKycCompleted()) {
                controller.checkMerchantStatusAndSwitch(Get.context!);
              } else {
                final mId = commonController.profileDataM.value.merchantProfile?.id;
                controller.showGstVerificationDialog(mId?.toString(), Get.context!);
              }
            };
          } else if (status == "draft") {
            title = 'Merchant';
            subtitle = 'Waiting for Admin Approval';
            trailingIcon = Icons.admin_panel_settings_outlined;
            onTap = () => controller.checkMerchantStatusAndSwitch(Get.context!);
          } else {
            // Case: Approved (completed)
            title = 'Merchant';
            subtitle = 'Switch to Merchant';
            onTap = ()=>controller.switchAccount(context);
          }
        }

        final emoji = title.toLowerCase() == 'merchant' ? Asset.role1 : Asset.contractor;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 60,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const Text(
              'Switch Account',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFFAF5E4)),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.05),
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Image.asset(emoji, height: 40, width: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: MyTexts.bold16.copyWith(color: MyColors.primary)),
                          const Gap(4),
                          Text(subtitle, style: MyTexts.medium14.copyWith(color: MyColors.black)),
                        ],
                      ),
                    ),
                    if (trailingIcon != null) Icon(trailingIcon, color: Colors.grey),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        );
      }),
    ),
  );
}
