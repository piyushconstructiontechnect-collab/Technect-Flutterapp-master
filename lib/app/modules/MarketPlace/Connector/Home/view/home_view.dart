import 'package:construction_technect/app/core/utils/imports.dart' hide Category;
import 'package:construction_technect/app/core/widgets/custom_drawer.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/controller/connector_home_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/hierarchy_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/view/subCategory/view/sub_category_view.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Projects/views/projects_view.dart';
import 'package:shimmer/shimmer.dart';

class ConnectorHomeView extends StatelessWidget {
  final CommonController commonController = Get.find();
  final ConnectorHomeController controller = Get.put(ConnectorHomeController());

  // Removed local getImageView in favor of the centralized one in common_fun.dart

  @override
  Widget build(BuildContext context) {
    return LoaderWrapper(
      isLoading: controller.isLoading,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => hideKeyboard(),
        child: Scaffold(
          backgroundColor: Colors.white, // ✅
          extendBodyBehindAppBar: true, // ✅
          // backgroundColor: MyColors.lightWhite,
          drawer: const CustomDrawer(),
          bottomNavigationBar: const ProjectsBottomNavBar(),
          body: Stack(
            children: [
              // Container(
              //   decoration: const BoxDecoration(
              //     image: DecorationImage(image: AssetImage(Asset.categoryBg), fit: BoxFit.cover),
              //   ),
              // ),
              Positioned.fill(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(height: 30, color: MyColors.lightWhite),
                    /* Center(
                    child: Text(
                      "MarketPlace",
                      style: MyTexts.bold20.copyWith(color: MyColors.primary),
                    ),
                  ),*/
                    ColoredBox(
                      color: MyColors.lightWhite,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                        child: Builder(
                          builder: (context) {
                            return Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    if (commonController.checkGuestAndRedirect(context)) return;
                                    // I want the drawer to open
                                    Scaffold.of(context).openDrawer();
                                  },
                                  behavior: HitTestBehavior.translucent,
                                  child: Obx(() {
                                    final profileImage = commonController.userImage;
                                    print("profileImage: $profileImage");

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
                                                text: commonController.userName.capitalizeFirst,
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
                                                  Get.toNamed(Routes.DELIVERY_LOCATION);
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
                                                        text: commonController
                                                            .getCurrentAddress()
                                                            .value,
                                                      ),
                                                      const WidgetSpan(
                                                        alignment: PlaceholderAlignment.middle,
                                                        child: Padding(
                                                          padding: EdgeInsets.only(left: 4),
                                                          child: Icon(
                                                            Icons.keyboard_arrow_down,
                                                            size: 16,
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
                                    ],
                                  ),
                                ),
                                const Gap(10),

                                /* if (myPref.getIsTeamLogin() == false)
                                    GestureDetector(
                                      onTap: () {
                                        Get.put<SwitchAccountController>(SwitchAccountController());
                                        showSwitchAccountBottomSheet(context);
                                        // Get.to(() => const ExploreView());
                                      },
                                      child: Stack(
                                        alignment: AlignmentGeometry.center,
                                        children: [
                                          Image.asset(Asset.explore, width: 18.w),
                                          Text(
                                            "Switch",
                                            style: MyTexts.medium14.copyWith(color: MyColors.white),
                                          ),
                                        ],
                                      ),
                                    ), */
                                GestureDetector(
                                  onTap: () {
                                    if (commonController.checkGuestAndRedirect(context)) return;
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
                                      colorFilter: ColorFilter.mode(
                                        MyColors.black,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                  ),
                                ),
                                const Gap(10),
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
                                      colorFilter: ColorFilter.mode(
                                        MyColors.black,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                  ),
                                ),
                                const Gap(10),
                                GestureDetector(
                                  onTap: () {
                                    if (commonController.checkGuestAndRedirect(context)) return;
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
                                      Asset.chat,
                                      width: 24,
                                      height: 24,
                                      colorFilter: ColorFilter.mode(
                                        MyColors.black,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                  ),
                                ),

                                //const Gap(10),
                                /*  Padding(
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                              child: Container(
                                width: 15.h,

                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(50),
                                  boxShadow: [
                                    BoxShadow(
                                      color: MyColors.grayEA.withValues(alpha: 0.32),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                                child: CommonTextField(
                                  onChange: (value) {
                                    //controller.onSearchChanged(value ?? "");
                                  },
                                  borderRadius: 50,
                                  hintText: 'Search',
                                  prefixIcon: SvgPicture.asset(
                                    Asset.searchIcon,
                                    height: 16,
                                    width: 16,
                                  ),
                                  //controller: controller.searchController,
                                  /*suffixIcon: Obx(
                                      () => controller.searchQuery.value.isNotEmpty
                                          ? GestureDetector(
                                              onTap: controller.clearSearch,
                                              child: const Icon(
                                                Icons.clear,
                                                color: MyColors.gray54,
                                              ),
                                            )
                                          : const SizedBox.shrink(),
                                    ), */
                                ),
                              ),
                            ), */
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                    // const Gap(8),
                    Container(
                      width: double.infinity,
                      color: MyColors.lightWhite,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0),
                        child: Obx(
                          () => SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(controller.connectorModuleData.length ?? 0, (
                                index,
                              ) {
                                final module = controller.connectorModuleData[index];

                                return Padding(
                                  padding: const EdgeInsets.only(right: 12),
                                  child: tabBar(
                                    onTap: () async {
                                      hideKeyboard();
                                      Get.printInfo(info: '✅ Module Name : ${module.name}');
                                      await controller.fetchMainCategoryFromCatalog(module);
                                      controller.marketPlace.value = index;
                                      Get.find<CommonController>().marketPlace.value = index;
                                    },
                                    iconUrl: module.image?.url,
                                    // explained below
                                    name: module.name ?? "-",
                                    isMarketPlace: controller.marketPlace.value == index,
                                  ),
                                );
                              }),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Obx(() {
                                // if (controller.isLoading.value) {
                                //   return const Padding(
                                //     padding: EdgeInsets.only(top: 50),
                                //     child: Center(child: CircularProgressIndicator()),
                                //   );
                                // }

                                final modulesData = controller.mainCategories;
                                // if (modulesData.isEmpty) {
                                //   return _buildComingSoon(context);
                                // }

                                return ListView.builder(
                                  shrinkWrap: true,
                                  padding: const EdgeInsets.only(top: 16),
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: modulesData.length,
                                  itemBuilder: (context, index) {
                                    final mainCategory = modulesData[index];
                                    // final categories =
                                    //     controller.categoryMap[mainCategory.id] ?? [];

                                    return Obx(() {
                                      final categories =
                                          controller.categoryMap[mainCategory.id] ?? [];

                                      if (categories.isEmpty) {
                                        return const SizedBox.shrink();
                                      }

                                      return _buildCategorySection(
                                        context,
                                        mainCategory,
                                        categories,
                                        route: Routes.SELECT_PRODUCT,
                                      );
                                    });
                                    // return _buildCategorySection(
                                    //   context,
                                    //   mainCategory,
                                    //   categories,
                                    //   route: Routes.SELECT_PRODUCT,
                                    // );
                                  },
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComingSoon(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.only(top: MediaQuery.of(context).size.height / 3.5),
        child: const Text("Coming soon"),
      ),
    );
  }

  /// ============================
  /// COMMON CATEGORY SECTION BUILDER
  /// ============================
  Widget _buildCategorySection(
    BuildContext context,
    dynamic mainCategory,
    List<Category> category, {
    required String route,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                mainCategory.name ?? '',
                style: MyTexts.bold18,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // const Icon(Icons.arrow_forward_ios, size: 20),
          ],
        ),
        SizedBox(height: 2.h),
        if (category.isNotEmpty)
          GridView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 12,
              mainAxisSpacing: 6,
              childAspectRatio: 0.45,
            ),
            itemCount: category.length,
            itemBuilder: (context, subIndex) {
              final subCategory = category[subIndex];

              return Padding(
                padding: const EdgeInsets.only(bottom: 24.0),
                child: GestureDetector(
                  onTap: () {
                    Get.to(
                      SubCategoryScreen(),
                      arguments: {
                        "selectedSubCategoryIdIndex": subIndex ?? 0,
                        "categoryData": category,
                        "mainCategoryName": mainCategory.name ?? '',
                      },
                    );
                  },
                  child: Container(
                    decoration: const BoxDecoration(
                      color: MyColors.lightWhite,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(10),
                        topRight: Radius.circular(10),
                        bottomLeft: Radius.circular(60), // more rounded bottom
                        bottomRight: Radius.circular(60), // more rounded bottom
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        /// 🔹 Title
                        Padding(
                          padding: const EdgeInsets.only(top: 20, left: 1, right: 1),
                          child: Text(
                            subCategory.name ?? '',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                            maxLines: 2,
                          ),
                        ),

                        /// 🔹 Circular Image (Large & Bottom Aligned)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 1),
                          child: Container(
                            height: 75,
                            width: 75,
                            decoration: const BoxDecoration(shape: BoxShape.circle),
                            child: ClipOval(
                              child: CachedNetworkImage(
                                imageUrl:
                                    subCategory.image?.url ??
                                    "https://d2gs70k7hsx3xo.cloudfront.net/placeholder.png",
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Shimmer.fromColors(
                                  baseColor: Colors.grey.shade300,
                                  highlightColor: Colors.grey.shade100,
                                  child: Container(
                                    height: 75,
                                    width: 75,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                                errorWidget: (context, url, error) =>
                                    const Icon(Icons.category, size: 40),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        // SizedBox(height: 2.h),
      ],
    );
  }

  Widget tabBar({
    required String? iconUrl,
    required String name,
    required bool isMarketPlace,
    required void Function()? onTap,
  }) {
    return SizedBox(
      width: 22.w,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isMarketPlace
                ? Colors
                      .white // 👈 Selected color
                : null, // 👈 Unselected color
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(12),
              topLeft: Radius.circular(12),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (iconUrl != null && iconUrl.isNotEmpty)
                CachedNetworkImage(
                  imageUrl: iconUrl,
                  height: 24,
                  width: 24,
                  fit: BoxFit.cover,

                  /// 🔥 SHIMMER PLACEHOLDER
                  placeholder: (context, url) => Shimmer.fromColors(
                    baseColor: Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100,
                    child: Container(
                      height: 24,
                      width: 24,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4), // small rounded look
                      ),
                    ),
                  ),

                  /// ❌ ERROR
                  errorWidget: (context, url, error) => const Icon(Icons.image, size: 24),
                )
              else
                const SizedBox(height: 24, width: 24),
              const SizedBox(height: 6),
              Text(
                name,
                style: MyTexts.medium14.copyWith(color: isMarketPlace ? Colors.black : Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HeaderText extends StatelessWidget {
  final String text;

  const HeaderText({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: MyTexts.medium17.copyWith(color: MyColors.black, fontFamily: MyTexts.SpaceGrotesk),
    );
  }
}
