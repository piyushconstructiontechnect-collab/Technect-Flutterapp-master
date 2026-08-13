import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/widgets/common_dashboard_component.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/dashboard/dashbaord_controller.dart';

class Dashboard extends StatelessWidget {
  final CommonController commonController = Get.find<CommonController>();
  final DashBoardController _controller = Get.put(DashBoardController());

  @override
  Widget build(BuildContext context) {
    return LoaderWrapper(
      isLoading: _controller.isLoading,
      child: GestureDetector(
        onTap: hideKeyboard,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                color: MyColors.tertiary,
                padding: const EdgeInsets.only(top: 55, bottom: 24),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Scaffold.of(context).openDrawer();
                      },
                      behavior: HitTestBehavior.translucent,
                      child: Obx(() {
                        final profileImage = commonController.userImage;

                        if (profileImage.isEmpty) {
                          return const Icon(
                            Icons.account_circle_sharp,
                            color: Colors.black,
                            size: 48,
                          );
                        }

                        return ClipOval(
                          child: getImageView(
                            finalUrl: profileImage,
                            fit: BoxFit.cover,
                            height: 48,
                            width: 48,
                          ),
                        );
                      }),
                    ),

                    SizedBox(width: 1.h),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Obx(() {
                            return RichText(
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: (commonController.userName.capitalizeFirst ?? "").isNotEmpty
                                        ? commonController.userName.capitalizeFirst
                                        : (myPref.role.val == "partner"
                                        ? "${commonController.profileData.value.data?.user?.firstName ?? ""} ${commonController.profileData.value.data?.user?.lastName ?? ""}".trim()
                                        : "${commonController.profileDataM.value.user?.firstName ?? ""} ${commonController.profileDataM.value.user?.lastName ?? ""}".trim()),
                                    style: MyTexts.medium16.copyWith(
                                      color: MyColors.fontBlack,
                                      fontFamily: MyTexts.SpaceGrotesk,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),

                          GestureDetector(
                            onTap: myPref.getIsTeamLogin()
                                ? null
                                : () {
                                    if (myPref.role.val == "partner") {
                                      Get.toNamed(Routes.MANUFACTURER_ADDRESS);
                                    } else {
                                      Get.toNamed(Routes.DELIVERY_LOCATION);
                                    }
                                  },
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  Asset.location,
                                  width: 9,
                                  height: 12.22,
                                  color: MyColors.custom('545454'),
                                ),
                                SizedBox(width: 0.4.h),
                                Expanded(
                                  child: Obx(() {
                                    return RichText(
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                      text: TextSpan(
                                        style: MyTexts.medium14.copyWith(
                                          color: MyColors.custom('545454'),
                                        ),
                                        children: [
                                          TextSpan(
                                            text: commonController.getCurrentAddress().value,
                                            style: const TextStyle(fontSize: 9),
                                          ),
                                          const WidgetSpan(
                                            alignment: PlaceholderAlignment.middle,
                                            child: Padding(
                                              padding: EdgeInsets.only(left: 4),
                                              child: Icon(
                                                Icons.keyboard_arrow_down,
                                                size: 12,
                                                color: Colors.black54,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ),
                              ],
                            ),
                          ),

                          // GestureDetector(
                          //   onTap: myPref.getIsTeamLogin()
                          //       ? null
                          //       : () {
                          //           if (myPref.role.val == "partner") {
                          //             Get.toNamed(Routes.MANUFACTURER_ADDRESS);
                          //           } else {
                          //             Get.toNamed(Routes.DELIVERY_LOCATION);
                          //           }
                          //         },
                          //   child: Row(
                          //     children: [
                          //       SvgPicture.asset(
                          //         Asset.location,
                          //         width: 9,
                          //         height: 12.22,
                          //         color: MyColors.custom('545454'),
                          //       ),
                          //       SizedBox(width: 0.4.h),
                          //       Expanded(
                          //         child: Obx(() {
                          //           return RichText(
                          //             overflow: TextOverflow.ellipsis,
                          //             maxLines: 1,
                          //             text: TextSpan(
                          //               style: MyTexts.medium14.copyWith(
                          //                 color: MyColors.custom('545454'),
                          //               ),
                          //               children: [
                          //                 TextSpan(
                          //                   text: commonController.getCurrentAddress().value,
                          //                 ),
                          //                 const WidgetSpan(
                          //                   alignment: PlaceholderAlignment.middle,
                          //                   child: Padding(
                          //                     padding: EdgeInsets.only(left: 4),
                          //                     child: Icon(
                          //                       Icons.keyboard_arrow_down,
                          //                       size: 16,
                          //                       color: Colors.black54,
                          //                     ),
                          //                   ),
                          //                 ),
                          //               ],
                          //             ),
                          //           );
                          //         }),
                          //       ),
                          //     ],
                          //   ),
                          // ),
                        ],
                      ),
                    ),
                    const Gap(4),
                    GestureDetector(
                      onTap: () {
                        Get.toNamed(Routes.NOTIFICATIONS);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: MyColors.white,
                          border: Border.all(color: MyColors.custom('EAEAEA')),
                          shape: BoxShape.circle,
                        ),
                        child: SvgPicture.asset(
                          Asset.notification,
                          width: 24,
                          height: 24,
                          colorFilter: ColorFilter.mode(MyColors.black, BlendMode.srcIn),
                        ),
                      ),
                    ),
                    const Gap(4),
                    GestureDetector(
                      onTap: () {
                        Get.toNamed(Routes.NEWS);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: MyColors.white,
                          border: Border.all(color: MyColors.custom('EAEAEA')),
                          shape: BoxShape.circle,
                        ),
                        child: SvgPicture.asset(
                          Asset.info,
                          width: 24,
                          height: 24,
                          colorFilter: ColorFilter.mode(MyColors.black, BlendMode.srcIn),
                        ),
                      ),
                    ),
                    const Gap(4),
                    GestureDetector(
                      onTap: () {
                        //Get.toNamed(Routes.NEWS);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: MyColors.white,
                          border: Border.all(color: MyColors.custom('EAEAEA')),
                          shape: BoxShape.circle,
                        ),
                        child: SvgPicture.asset(
                          Asset.chat,
                          width: 24,
                          height: 24,
                          colorFilter: ColorFilter.mode(MyColors.black, BlendMode.srcIn),
                        ),
                      ),
                    ),
                  ],
                ).paddingSymmetric(horizontal: 16),
              ),
              CommonDashboard(),
            ],
          ),
        ),
      ),
    );
  }
}
