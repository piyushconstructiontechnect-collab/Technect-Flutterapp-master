import 'dart:developer';

import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/widgets/no_network.dart';
import 'package:construction_technect/app/modules/CRM/bottom/controllers/bottom_controller.dart';
import 'package:construction_technect/app/modules/CRM/chat/views/crm_chat_list_screen.dart';
import 'package:construction_technect/app/modules/CRM/dashboard/mainDashboard/views/crm_dashboard_screen.dart';
import 'package:construction_technect/app/modules/CRM/home/views/crm_home_view.dart';
import 'package:construction_technect/app/modules/CRM/more/views/more_screen.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/switchAccount/switch_account_controller.dart';
import 'package:flutter_offline/flutter_offline.dart';
import 'package:upgrader/upgrader.dart';

class CRMBottomBarView extends GetView<CRMBottomController> {
  final commonController = Get.find<CommonController>();

  @override
  Widget build(BuildContext context) {
    log('Token ~~~>> ${myPref.getToken()}');

    return OfflineBuilder(
      child: _buildUpgradeAlert(context),
      connectivityBuilder:
          (
            BuildContext context,
            List<ConnectivityResult> connectivity,
            Widget child,
          ) {
            final bool connected = !connectivity.contains(
              ConnectivityResult.none,
            );

            if (!connected && !controller.isBottomSheetOpen.value) {
              controller.isBottomSheetOpen.value = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                showModalBottomSheet(
                  context: context,
                  isDismissible: false,
                  enableDrag: false,
                  isScrollControlled: true,
                  backgroundColor: Colors.white,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(16.0),
                    ),
                  ),
                  builder: (_) =>
                      PopScope(canPop: false, child: NoInternetBottomSheet()),
                ).whenComplete(() {
                  controller.isBottomSheetOpen.value = false;
                });
              });
            } else if (connected && controller.isBottomSheetOpen.value) {
              controller.isBottomSheetOpen.value = false;
              Get.back();
            }

            return child;
          },
    );
  }

  Widget _buildUpgradeAlert(BuildContext context) {
    return UpgradeAlert(
      dialogStyle: UpgradeDialogStyle.cupertino,
      shouldPopScope: () => true,
      barrierDismissible: true,
      upgrader: Upgrader(durationUntilAlertAgain: const Duration(days: 1)),
      child: Obx(() {
        return Scaffold(
          backgroundColor: Colors.white,
          body: _getCurrentScreen(),
          bottomNavigationBar: _buildBottomBar(),
        );
      }),
    );
  }

  void _showCrmVrmSwitchSheet(
    BuildContext context,
    CommonController commonController,
  ) {
    log("Role ${myPref.getRole()}");
    Get.bottomSheet(
      myPref.getRole() != "connector"
          ? Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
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
                  _switchTile(
                    title: 'Connector',
                    subtitle: 'Switch to Connector',
                    asset: Asset.contractor,
                    onTap: () {
                      Get.back();
                      Get.put<SwitchAccountController>(
                        SwitchAccountController(),
                      ).switchAccount(context);
                      log("what567 ${myPref.getRole()}");
                      Get.offAllNamed(Routes.VRM_MAIN);
                    },
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            )
          : Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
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
                  _switchTile(
                    title: 'Merchant',
                    subtitle: 'Switch to Merchant',
                    asset: Asset.contractor,
                    onTap: () {
                      Get.back();
                      Get.put<SwitchAccountController>(
                        SwitchAccountController(),
                      ).switchAccount(context);
                      log("what879 ${myPref.getRole()}");
                      Get.offAllNamed(Routes.CRM_MAIN);
                    },
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _switchTile({
    required String title,
    required String subtitle,
    required String asset,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: MyColors.custom('EAEAEA')),
          borderRadius: BorderRadius.circular(12),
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
            Image.asset(asset, height: 40, width: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: MyTexts.bold16.copyWith(color: MyColors.fontBlack),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: MyTexts.regular12.copyWith(color: MyColors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _getCurrentScreen() {
    switch (controller.currentIndex.value) {
      case 0:
        return CRMHomeView();
      case 1:
        return const CRMDashboardScreen();
      case 2:
        return const CRMChatListScreen();
      case 3:
        return CRMMoreScreen();
      default:
        return CRMMoreScreen();
    }
  }

  // Widget _buildBottomBar(BuildContext context) {
  //   log("Cont ${controller.myRole.value}");
  //   return Column(
  //     mainAxisSize: MainAxisSize.min,
  //     children: [
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //         children: [
  //           Expanded(
  //             child: Container(
  //               margin: const EdgeInsets.only(right: 20, left: 20, bottom: 20),
  //               padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
  //               decoration: BoxDecoration(
  //                 borderRadius: BorderRadius.circular(100),
  //                 color: Colors.white,
  //                 gradient: const LinearGradient(
  //                   begin: Alignment.topCenter,
  //                   end: Alignment.bottomCenter,
  //                   colors: [Colors.white, MyColors.tertiary],
  //                 ),
  //               ),
  //               child: Row(
  //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                 children: [
  //                   bottomBar(
  //                     Asset.home,
  //                     Asset.home1,
  //                     '',
  //                     onTap: () {
  //                       controller.currentIndex.value = 0;
  //                     },
  //                     index: 0,
  //                   ),
  //                   bottomBar(
  //                     Asset.category,
  //                     Asset.category1,
  //                     '',
  //                     onTap: () {
  //                       controller.currentIndex.value = 1;
  //                     },
  //                     index: 1,
  //                   ),
  //                   if (PermissionLabelUtils.canShow(PermissionKeys.crmAddLead))
  //                     bottomBar(
  //                       Asset.add,
  //                       Asset.add,
  //                       myPref.role.val != "connector" ? "" : '',
  //                       onTap: onSellTap,
  //                     ),
  //                   bottomBar(
  //                     Asset.connection,
  //                     Asset.connection1,
  //                     '',
  //                     onTap: () {
  //                       controller.currentIndex.value = 2;
  //                     },
  //                     index: 2,
  //                   ),
  //                   bottomBar(
  //                     Asset.more,
  //                     Asset.more1,
  //                     '',
  //                     onTap: () {
  //                       controller.currentIndex.value = 3;
  //                     },
  //                     index: 3,
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ),
  //           if (myPref.getIsTeamLogin() == false)
  //             GestureDetector(
  //               onTap: () {
  //                 Get.put<SwitchCRMAccountController>(SwitchCRMAccountController());
  //                 log("Switch Account Clicked");
  //                 // showSwitchCRMAccountBottomSheet();
  //                 // Get.put<SwitchAccountController>(SwitchAccountController());
  //                 // _showCrmVrmSwitchSheet(context, commonController);
  //               },
  //               child: Container(
  //                 margin: const EdgeInsets.only(bottom: 20, right: 10),
  //                 padding: const EdgeInsets.all(16),
  //                 decoration: const BoxDecoration(
  //                   color: Color(0xFF1B2F62),
  //                   borderRadius: BorderRadius.all(Radius.circular(30)),
  //                 ),
  //                 child: Column(
  //                   children: [
  //                     const Icon(Icons.autorenew, color: Colors.white, size: 30),
  //
  //                     Text(
  //                       myPref.getRole() == "connector" ? "Connector" : "Merchant",
  //                       style: MyTexts.medium12.copyWith(color: Colors.white),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //         ],
  //       ),
  //     ],
  //   );
  // }
  Widget _buildBottomBar() {
    return Stack(
      alignment: Alignment.bottomCenter,
      clipBehavior: Clip.none,
      children: [
        CustomPaint(
          size: Size(100.w, 100),
          painter: BNBCustomPainter(),
          child: Container(
            height: 100,
            padding: const EdgeInsets.only(left: 10, right: 10, bottom: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _bottomBar(
                  Asset.home,
                  Asset.home1,
                  'Home',
                  index: 0,
                  onTap: () => controller.currentIndex.value = 0,
                ),
                _bottomBar(
                  Asset.connection,
                  Asset.connection1,
                  controller.currentIndex.value == 0?'Connect':'Lead',
                  index: 1,
                  onTap: () => controller.currentIndex.value = 1,
                ),
                const SizedBox(width: 40),
                _bottomBar(
                  Asset.setting,
                  Asset.setting,
                  controller.currentIndex.value == 0?'Setting': 'Task',
                  index: 3, // Menu/Setting index
                  onTap: () {
                    // Logic for profile tap
                    Get.toNamed(Routes.SETTING);
                  },
                ),
                _bottomBar(
                  Asset.person,
                  Asset.person,
                  controller.currentIndex.value == 0?'Profile':'Chat',
                  index: 4, // Profile index (need to add to controller if not exists)
                  onTap: () {
                    // Logic for profile tap
                    Get.toNamed(Routes.PROFILE);
                  },
                ),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: 12,
          child: GestureDetector(
            onTap: () async {
              // await commonController.fetchProfileDataM();
              // Get.put<SwitchAccountController>(SwitchAccountController());
                // showSwitchAccountBottomSheet(context);
            },
            child: Container(
              width: 65,
              height: 115,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF1B4F92), Color(0xFF1B2F62)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                boxShadow: [
                  BoxShadow(color: Colors.blue.withOpacity(0.3), spreadRadius: 4, blurRadius: 8),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.autorenew, color: Colors.white, size: 20),
                  Text(
                    'Switch',
                    style: MyTexts.medium10.copyWith(color: Colors.white, fontSize: 8),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void onSellTap() {
    Get.toNamed(
      Routes.ADD_LEAD,
      arguments: {
        "onLeadCreate": () {
          Get.back();
        },
      },
    );
  }
  Widget _bottomBar(
      String icon,
      String icon2,
      String name, {
        required int index,
        void Function()? onTap,
      }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.translucent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Obx(
                () => SvgPicture.asset(
              controller.currentIndex.value == index ? icon2 : icon,
              height: 24,
              width: 24,
              colorFilter: ColorFilter.mode(
                controller.currentIndex.value == index
                    ? const Color(0xFF1B2F62)
                    : const Color(0xFF555555),
                BlendMode.srcIn,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            name,
            style: MyTexts.medium14.copyWith(
              color: controller.currentIndex.value == index
                  ? const Color(0xFF1B2F62)
                  : const Color(0xFF555555),
              fontWeight: controller.currentIndex.value == index
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
          // Text(name, style: MyTexts.medium14),
        ],
      ),
    );
  }

  Widget bottomBar(
    String icon,
    String icon2,
    String name, {
    void Function()? onTap,
    int? index,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.translucent,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Obx(
            () => SvgPicture.asset(
              controller.currentIndex.value == index ? icon2 : icon,
              height: 24,
              width: 24,
            ),
          ),
          Text(name, style: MyTexts.medium14),
        ],
      ),
    );
  }
}
class BNBCustomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = MyColors.tertiary
      ..style = PaintingStyle.fill;

    const double cornerRadius = 40.0;
    const double notchWidth = 80.0;
    const double topY = 25.0;

    final Path path = Path();
    path.moveTo(0, size.height);
    path.lineTo(0, topY + cornerRadius);
    path.quadraticBezierTo(0, topY, cornerRadius, topY); // Top-left rounded edge

    path.lineTo(size.width / 2 - notchWidth / 2 - 12, topY);

    // Smooth transition into the notch
    path.quadraticBezierTo(
      size.width / 2 - notchWidth / 2,
      topY,
      size.width / 2 - notchWidth / 2,
      topY + 8,
    );

    // The notch circle cutout
    path.arcToPoint(
      Offset(size.width / 2 + notchWidth / 2, topY + 8),
      radius: const Radius.circular(notchWidth / 2.2),
      clockwise: false,
    );

    // Smooth transition out of the notch
    path.quadraticBezierTo(
      size.width / 2 + notchWidth / 2,
      topY,
      size.width / 2 + notchWidth / 2 + 12,
      topY,
    );

    path.lineTo(size.width - cornerRadius, topY);
    path.quadraticBezierTo(
      size.width,
      topY,
      size.width,
      topY + cornerRadius,
    ); // Top-right rounded edge

    path.lineTo(size.width, size.height);

    // Bottom edge with center curve
    path.lineTo(size.width / 2 + notchWidth / 2 + 20, size.height);
    path.quadraticBezierTo(
      size.width / 2,
      size.height + 15,
      size.width / 2 - notchWidth / 2 - 20,
      size.height,
    );

    path.lineTo(0, size.height);
    path.close();

    canvas.drawShadow(path, Colors.black.withOpacity(0.5), 8, true);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return false;
  }
}

