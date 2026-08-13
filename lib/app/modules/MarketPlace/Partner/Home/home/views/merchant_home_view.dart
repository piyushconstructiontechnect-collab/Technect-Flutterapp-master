import 'package:construction_technect/app/core/utils/common_appbar.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/widgets/location_screen.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/category_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/view/subCategory/controller/sub_category_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/controller/home_controller.dart';
import 'package:construction_technect/app/modules/OnBoarding/controller/on_boarding_controller.dart';

class MerchantHomeView extends StatelessWidget {
  //final CommonController commonController = Get.find();
  final HomeController controller = Get.put(HomeController());
  final SubCategoryController controllerss = Get.find<SubCategoryController>();

  final controllers = Get.put(OnBoardingController());


  static const double _selectionBarWidth = 5.0;
  static const double _leftPanelWidth = 0.27;
  static const double _itemHeight = 120.0;
  static const double _imageHeight = 80.0;

  static const double _horizontalPadding = 10.0;
  static const double _itemSpacing = 8.0;
  static const Color _sidebarBgColor = Color(0xFFF8F9FA);
  static const Color _itemBgColor = Color(0xFFFAFBFF);
  static const Color _borderColor = Color(0xFFE9ECEF);
  static const Color _dividerColor = Color(0xFFEAEAEA);

  @override
  Widget build(BuildContext context) {

    final Map<String, dynamic> args = (Get.arguments ?? {}) as Map<String, dynamic>;

    final int selectedIndexFromPrev = args["selectedSubCategoryIdIndex"] ?? 0;

    final List<CCategory> categoryData = args["categoryData"] ?? [];

    /// 🔥 AUTO LOAD FROM PREVIOUS SCREEN
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (categoryData.isNotEmpty && selectedIndexFromPrev < categoryData.length) {
        controller.selectedIndex.value = selectedIndexFromPrev;
        controller.loadSubCategories(
          categoryId: categoryData[selectedIndexFromPrev].id ?? "",
          categoryName: categoryData[selectedIndexFromPrev].name,
        );
      }
      final locationController = Get.put(LocationController());

      /// 2️⃣ Fetch address API
      await locationController.fetchAddresses();

      /// 3️⃣ Open BottomSheet
      controllerss.openLocationBottomSheet();
    });
    return LoaderWrapper(
      isLoading: controller.isLoading,
      child: SafeArea(
        child: Scaffold(
          backgroundColor: MyColors.white,
          appBar: CommonAppBar(
            title: Obx(
              () => Text(
                controller.selectedCategoryName.value.isNotEmpty
                    ? controller.selectedCategoryName.value
                    : "Marketplace",
                style: MyTexts.medium18.copyWith(color: Colors.black),
              ),
            ),
            isCenter: false,
            actions: [
              GestureDetector(
                onTap: () {
                  if (Get.find<CommonController>().checkGuestAndRedirect(context)) return;
                  //Get.toNamed(Routes.NOTIFICATIONS);
                },
                child: SvgPicture.asset(
                  Asset.location,
                  width: 24,
                  height: 24,
                  colorFilter: const ColorFilter.mode(Color(0xFF2E2E2E), BlendMode.srcIn),
                ),
              ),
              const Gap(20),
              GestureDetector(
                onTap: () {
                  if (Get.find<CommonController>().checkGuestAndRedirect(context)) return;
                  //Get.toNamed(Routes.NOTIFICATIONS);
                },
                child: SvgPicture.asset(
                  Asset.searchIcon,
                  width: 24,
                  height: 24,
                  colorFilter: const ColorFilter.mode(Color(0xFF2E2E2E), BlendMode.srcIn),
                ),
              ),
              const Gap(20),
            ],
          ),
          body: Stack(
            children: [
              Container(
                color: Colors.white,
                /*decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(Asset.categoryBg),
                    fit: BoxFit.cover,
                  ),
                ), */
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /*Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          Get.toNamed(Routes.ACCOUNT);
                        },
                        behavior: HitTestBehavior.translucent,
                        child: Obx(() {
                          final isTeamLogin = myPref.getIsTeamLogin();

                          final profileImage = isTeamLogin
                              ? Get.find<CommonController>()
                                        .profileData
                                        .value
                                        .data
                                        ?.teamMember
                                        ?.profilePhoto ??
                                    ''
                              : commonController
                                        .profileData
                                        .value
                                        .data
                                        ?.user
                                        ?.image ??
                                    '';

                          if (profileImage.isEmpty) {
                            return const Icon(
                              Icons.account_circle_sharp,
                              color: Colors.black,
                              size: 48,
                            );
                          }

                          return ClipOval(
                            child: getImageView(
                              finalUrl:
                                  "${APIConstants.bucketUrl}$profileImage",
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
                              final isTeamLogin = myPref.getIsTeamLogin();

                              final firstName = isTeamLogin
                                  ? commonController
                                            .profileData
                                            .value
                                            .data
                                            ?.teamMember
                                            ?.firstName ??
                                        ''
                                  : commonController
                                            .profileData
                                            .value
                                            .data
                                            ?.user
                                            ?.firstName ??
                                        '';

                              final lastName = isTeamLogin
                                  ? commonController
                                            .profileData
                                            .value
                                            .data
                                            ?.teamMember
                                            ?.lastName ??
                                        ''
                                  : commonController
                                            .profileData
                                            .value
                                            .data
                                            ?.user
                                            ?.lastName ??
                                        '';

                              return RichText(
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text:
                                          '${firstName.capitalizeFirst} ${lastName.capitalizeFirst}!',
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
                                        Get.toNamed(
                                          Routes.MANUFACTURER_ADDRESS,
                                        );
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
                                              alignment:
                                                  PlaceholderAlignment.middle,
                                              child: Padding(
                                                padding: EdgeInsets.only(
                                                  left: 4,
                                                ),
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
                      if (myPref.getIsTeamLogin() == false)
                        GestureDetector(
                          onTap: () {
                            Get.put<SwitchAccountController>(
                                SwitchAccountController());
                            showSwitchAccountBottomSheet(context);
                            // Get.to(() => const ExploreView());
                          },
                          child: Stack(
                            alignment: AlignmentGeometry.center,
                            children: [
                              Image.asset(Asset.explore, width: 18.w),
                              Text(
                                "Switch",
                                style: MyTexts.medium14
                                    .copyWith(color: MyColors.white),
                              ),
                            ],
                          ),
                        ),
                      Padding(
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
                      ),
                    ],
                  ),*/
                  const Divider(thickness: 1.0, color: MyColors.gra54EA),
                  Expanded(
                    child: Row(
                      children: [
                        buildSideBar(context, categoryData),
                        const Gap(4),
                        Expanded(
                          child: Column(
                            children: [
                              _buildFilterButtons(context),
                              const Gap(4),
                              Flexible(
                                child: Obx(() {
                                  return Column(
                                    children: [
                                      _buildSubCategoryChips(context),
                                      const Gap(4),
                                      Flexible(
                                        child: controller.isGridView.value
                                            ? _buildServicesGrid(context)
                                            : buildMaterialListView(context),
                                      ),
                                    ],
                                  );
                                }),
                              ),
                              //_buildServicesGrid(context)),
                            ],
                          ),
                        ),
                        const Gap(4),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterButton({
    required String label,
    required String iconPath,
    void Function()? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.translucent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: MyTexts.medium14.copyWith(color: MyColors.custom('2E2E2E'))),
            const SizedBox(width: 4),
            SvgPicture.asset(iconPath, width: 16, height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSubCategoryChips(BuildContext context) {
    return Obx(() {
      final subCategories = controller.subCategoryData.value.data ?? [];

      if (subCategories.isEmpty) {
        return const SizedBox.shrink();
      }

      return SizedBox(
        height: 50,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: subCategories.length,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemBuilder: (context, index) {
            final subCat = subCategories[index];

            return Obx(() {
              final isSelected = controller.selectedSubCategoryId.value == subCat.id;

              return Padding(
                padding: const EdgeInsets.only(right: 10, top: 8, bottom: 8),
                child: GestureDetector(
                  onTap: () {
                    controller.loadCategoryProducts(
                      subCategoryId: subCat.id ?? "",
                      subCategoryName: subCat.name,
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? MyColors.primary : Colors.grey[100],
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isSelected ? MyColors.primary : Colors.grey[300]!),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: MyColors.primary.withValues(alpha: 0.3),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        subCat.name ?? "",
                        style: MyTexts.medium12.copyWith(
                          color: isSelected ? Colors.white : MyColors.gray54,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            });
          },
        ),
      );
    });
  }

  Widget _buildFilterButtons(BuildContext context) {
    //final controller = Get.find<ConstructionServiceController>();
    return Row(
      children: [
        const Gap(2),
        _buildFilterButton(
          label: 'Sort',
          iconPath: Asset.sort,
          onTap: () => controller.showSortBottomSheet(context),
        ),
        const Gap(2),
        _buildFilterButton(
          label: 'Radius',
          iconPath: Asset.location,
          onTap: () => controller.showRadiusBottomSheet(context),
        ),
        const Gap(2),
        _buildFilterButton(
          label: 'Filter',
          iconPath: Asset.filter,
          onTap: () => controller.showFilterBottomSheet(context),
        ),
        const Spacer(),
        const Gap(2),
        GestureDetector(
          onTap: () => controller.isGridView.value = !controller.isGridView.value,
          behavior: HitTestBehavior.translucent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Obx(() {
              return Icon(
                controller.isGridView.value ? Icons.list : Icons.grid_view,
                size: 20,
                color: MyColors.custom('2E2E2E'),
              );
            }),
          ),
        ),

        const Gap(2),
      ],
    );
  }

  Widget _buildServicesGrid(BuildContext context) {
    final controller = Get.find<HomeController>();

    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.categoryProductData.value.data == null ||
          controller.categoryProductData.value.data!.isEmpty) {
        return const Center(child: Text("No Products Found"));
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          final double itemWidth = (constraints.maxWidth - 12) / 2;

          final double itemHeight = itemWidth + 165;

          return GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            itemCount: controller.categoryProductData.value.data!.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: itemWidth / itemHeight,
              crossAxisSpacing: 5,
              mainAxisSpacing: 17,
            ),
            itemBuilder: (context, index) {
              final product = controller.categoryProductData.value.data![index];

              const String defaultImage =
                  "https://static.vecteezy.com/system/resources/thumbnails/027/078/450/small/construction-of-new-building-with-reinforced-concrete-floors-construction-of-modern-design-architecture-project-in-downtown-high-rise-multi-storey-building-construction-generative-ai-photo.jpg";
              String imageUrl;

              if (product.images != null && product.images!.isNotEmpty) {
                imageUrl = product.images![0];
              } else {
                imageUrl = defaultImage;
              }
              return Stack(
                children: [
                  Container(
                    padding: EdgeInsets.all(3.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(2.w),
                      border: Border.all(color: MyColors.gra54EA),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// IMAGE SECTION
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(2.w),
                              child: SizedBox(
                                height: 14.h,
                                width: double.infinity,
                                child: CachedNetworkImage(
                                  imageUrl: imageUrl,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) =>
                                      const Center(child: CircularProgressIndicator()),
                                  errorWidget: (context, url, error) =>
                                      Image.network(defaultImage, fit: BoxFit.cover),
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 1.5.h),

                        /// Product Name
                        Text(
                          product.name ?? "",
                          style: MyTexts.bold12.copyWith(fontSize: 13.sp),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 0.8.h),

                        /// Description / Category
                        Text(
                          product.categoryName ?? "",
                          style: MyTexts.medium12.copyWith(color: const Color(0xFF545454)),
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 0.8.h),

                        const Gap(7),

                        /// Price Section
                        Container(
                          height: 38,
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0x00FFF9BD), Color(0xFFFFF9BD)],
                            ),
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "₹ ${product.price ?? '0'} / ${product.unit ?? 'Unit'}",
                              style: MyTexts.medium15,
                            ),
                          ),
                        ),

                        const Gap(6),

                        /// DETAILS BUTTON
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: RoundedButton(
                            buttonName: "View Details",
                            onTap: () {
                              // Navigate to Product Details
                            },
                            height: 4.h,
                            fontSize: 13.sp,
                            borderRadius: 1.5.w,
                            style: MyTexts.medium13.copyWith(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      );
    });
  }

  // Widget _buildServicesGrid(BuildContext context) {
  //   return LayoutBuilder(
  //     builder: (context, constraints) {
  //       final double itemWidth =
  //           (constraints.maxWidth - (2 * 10)) / 2;
  //
  //       final double itemHeight = itemWidth + 165;
  //
  //       return GridView.builder(
  //         itemCount: 10,
  //         gridDelegate:
  //         SliverGridDelegateWithFixedCrossAxisCount(
  //           crossAxisCount: 2,
  //           childAspectRatio: itemWidth / itemHeight,
  //           crossAxisSpacing: 12,
  //           mainAxisSpacing: 17,
  //         ),
  //         itemBuilder: (context, index) {
  //           return Stack(
  //             children: [
  //               Container(
  //                 padding: EdgeInsets.all(3.w),
  //                 decoration: BoxDecoration(
  //                   borderRadius:
  //                   BorderRadius.all(Radius.circular(2.w)),
  //                   border: Border.all(
  //                     color: MyColors.gra54EA,
  //                     width: 1.0,
  //                   ),
  //                 ),
  //                 child: Column(
  //                   crossAxisAlignment:
  //                   CrossAxisAlignment.start,
  //                   children: [
  //                     /// IMAGE SECTION
  //                     Stack(
  //                       children: [
  //                         SizedBox(
  //                           height: 12.h,
  //                           width: double.infinity,
  //                           child: ClipRRect(
  //                             borderRadius:
  //                             const BorderRadius.all(
  //                               Radius.circular(11),
  //                             ),
  //                             child: Image.asset(
  //                               Asset.building,
  //                               fit: BoxFit.cover,
  //                             ),
  //                           ),
  //                         ),
  //
  //                         /// KM Badge
  //                         Align(
  //                           alignment: Alignment.topLeft,
  //                           child: Container(
  //                             height: 16,
  //                             padding:
  //                             const EdgeInsets.symmetric(
  //                                 horizontal: 6),
  //                             decoration:
  //                             const BoxDecoration(
  //                               color: Colors.white,
  //                               borderRadius:
  //                               BorderRadius.only(
  //                                 bottomRight:
  //                                 Radius.circular(4),
  //                                 topLeft:
  //                                 Radius.circular(4),
  //                               ),
  //                             ),
  //                             child: Center(
  //                               child: Text(
  //                                 "32 KM",
  //                                 style: MyTexts.regular12
  //                                     .copyWith(
  //                                   fontSize: 10,
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //
  //                     SizedBox(height: 1.5.h),
  //
  //                     /// PROJECT NAME
  //                     Text(
  //                       "Luna's Tranquil Project",
  //                       style: MyTexts.bold12
  //                           .copyWith(fontSize: 13.sp),
  //                       maxLines: 1,
  //                       overflow: TextOverflow.ellipsis,
  //                     ),
  //
  //                     SizedBox(height: 0.8.h),
  //
  //                     /// OWNER SECTION
  //                     Row(
  //                       children: [
  //                         ClipOval(
  //                           child: Image.asset(
  //                             Asset.renovation,
  //                             width: 6.w,
  //                             height: 6.w,
  //                             fit: BoxFit.cover,
  //                           ),
  //                         ),
  //                         const Gap(4),
  //                         Expanded(
  //                           child: Text(
  //                             "Saanvi Kumari",
  //                             style: MyTexts.medium12
  //                                 .copyWith(
  //                               color:
  //                               const Color(0xFF545454),
  //                             ),
  //                             overflow:
  //                             TextOverflow.ellipsis,
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //
  //                     SizedBox(height: 1.h),
  //
  //                     /// LOCATION
  //                     Row(
  //                       children: [
  //                         Icon(
  //                           Icons
  //                               .location_on_outlined,
  //                           color:
  //                           const Color(0xFF545454),
  //                           size: 12.sp,
  //                         ),
  //                         SizedBox(width: 1.w),
  //                         Expanded(
  //                           child: Text(
  //                             "Jayanagar, BNG 560078",
  //                             style: MyTexts
  //                                 .regular12
  //                                 .copyWith(
  //                               color:
  //                               const Color(
  //                                   0xFF545454),
  //                               fontSize: 10.sp,
  //                             ),
  //                             overflow:
  //                             TextOverflow.ellipsis,
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //
  //                     const Gap(7),
  //
  //                     /// PRICE SECTION
  //                     Container(
  //                       height: 38,
  //                       width: double.infinity,
  //                       decoration: BoxDecoration(
  //                         gradient:
  //                         LinearGradient(
  //                           begin: Alignment.topCenter,
  //                           end:
  //                           Alignment.bottomCenter,
  //                           colors: [
  //                             const Color(
  //                                 0xFFFFF9BD)
  //                                 .withValues(
  //                                 alpha: 0),
  //                             const Color(
  //                                 0xFFFFF9BD),
  //                           ],
  //                         ),
  //                       ),
  //                       child: Align(
  //                         alignment:
  //                         Alignment.centerLeft,
  //                         child: Text(
  //                           "₹ 1600 Sqft",
  //                           style:
  //                           MyTexts.medium15,
  //                         ),
  //                       ),
  //                     ),
  //
  //                     const Gap(6),
  //
  //                     /// BUTTON
  //                     Padding(
  //                       padding:
  //                       const EdgeInsets.symmetric(
  //                           horizontal: 8),
  //                       child: RoundedButton(
  //                         buttonName: "Connect",
  //                         onTap: () {},
  //                         height: 4.h,
  //                         fontSize: 13.sp,
  //                         borderRadius: 1.5.w,
  //                         style: MyTexts.medium13
  //                             .copyWith(
  //                             color:
  //                             Colors.white),
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //
  //               /// STATUS BADGE
  //               Align(
  //                 alignment: Alignment.topRight,
  //                 child: Container(
  //                   height: 18,
  //                   padding:
  //                   const EdgeInsets.symmetric(
  //                       horizontal: 8),
  //                   decoration:
  //                   const BoxDecoration(
  //                     color: Color(0xFFC1FFC3),
  //                     borderRadius:
  //                     BorderRadius.only(
  //                       topLeft:
  //                       Radius.circular(12),
  //                       topRight:
  //                       Radius.circular(12),
  //                       bottomLeft:
  //                       Radius.circular(5),
  //                     ),
  //                   ),
  //                   child: Center(
  //                     child: Text(
  //                       "Ongoing",
  //                       style: MyTexts
  //                           .regular12
  //                           .copyWith(
  //                           fontSize: 8),
  //                     ),
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           );
  //         },
  //       );
  //     },
  //   );
  // }

  Widget buildMaterialListView(BuildContext context) {
    final controller = Get.find<HomeController>();

    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.categoryProductData.value.data == null ||
          controller.categoryProductData.value.data!.isEmpty) {
        return const Center(child: Text("No Products Found"));
      }

      return ListView.builder(
        itemCount: controller.categoryProductData.value.data?.length,
        shrinkWrap: true,
        itemBuilder: (context, index) {
          final product = controller.categoryProductData.value.data?[index];
          const String defaultImage =
              "https://static.vecteezy.com/system/resources/thumbnails/027/078/450/small/construction-of-new-building-with-reinforced-concrete-floors-construction-of-modern-design-architecture-project-in-downtown-high-rise-multi-storey-building-construction-generative-ai-photo.jpg";

          String imageUrl;

          if (product?.images != null && product!.images!.isNotEmpty) {
            imageUrl = product.images![0];
          } else {
            imageUrl = defaultImage;
          }
          return Container(
            padding: EdgeInsets.all(3.w),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(2.w)),
              border: Border.all(color: MyColors.gra54EA),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(2.w),
                  child: SizedBox(
                    height: 12.h,
                    width: 12.h,
                    child: CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                          const Center(child: CircularProgressIndicator()),
                      errorWidget: (context, url, error) =>
                          Image.network(defaultImage, fit: BoxFit.cover),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product?.name ?? "",
                        style: MyTexts.bold12.copyWith(fontSize: 13.sp),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        product?.categoryName ?? "",
                        style: MyTexts.medium12.copyWith(color: const Color(0xFF545454)),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Gap(7),
                      Container(
                        height: 38,
                        width: double.maxFinite,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              const Color(0xFFFFF9BD).withValues(alpha: 0),
                              const Color(0xFFFFF9BD),
                            ],
                          ),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "₹ ${product?.price ?? '0'} / ${product?.unit ?? 'Unit'}",
                            style: MyTexts.medium15,
                          ),
                        ),
                      ),
                      const Gap(6),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: RoundedButton(
                          buttonName: "View Details",
                          onTap: () {
                            // Navigate to details
                          },
                          height: 4.h,
                          fontSize: 13.sp,
                          borderRadius: 1.5.w,
                          style: MyTexts.medium13.copyWith(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }

  Widget buildSideBar(BuildContext context, List<CCategory> categoryData) {
    return Container(
      width: MediaQuery.of(context).size.width * _leftPanelWidth,
      decoration: const BoxDecoration(
        color: _sidebarBgColor,
        border: Border(right: BorderSide(color: _borderColor)),
      ),
      child: ListView.separated(
        itemCount: categoryData.length,
        separatorBuilder: (context, index) =>
            const Divider(height: 1, color: _dividerColor, thickness: 1),
        itemBuilder: (context, index) {
          final category = categoryData[index];

          return Obx(() {
            // final imageUrl = category.image?.toString() ?? "";

            final isSelected = controller.selectedIndex.value == index;

            return GestureDetector(
              onTap: () {
                controller.selectedIndex.value = index;
                controller.loadSubCategories(
                  categoryId: category.id ?? "",
                  categoryName: category.name,
                );
              },
              child: Container(
                height: _itemHeight,
                color: _itemBgColor,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        /// 🔥 Selection Bar
                        Container(
                          width: _selectionBarWidth,
                          height: _imageHeight,
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.horizontal(right: Radius.circular(10)),
                            color: isSelected ? MyColors.primary : Colors.transparent,
                          ),
                        ),

                        const SizedBox(width: _selectionBarWidth),

                        /// 🔥 Image Section
                        Expanded(
                          child: Container(
                            height: _imageHeight,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  MyColors.custom('EAEAEA').withValues(alpha: 0),
                                  MyColors.custom('EAEAEA'),
                                ],
                              ),
                            ),
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
                                child: CachedNetworkImage(
                                  imageUrl:
                                      category.image?.url ?? "https://d2gs70k7hsx3xo.cloudfront.net/placeholder.png",
                                  fit: BoxFit.fill,
                                  placeholder: (context, url) =>
                                      const Center(child: CircularProgressIndicator()),
                                  errorWidget: (context, url, error) =>
                                      const Icon(Icons.category, color: MyColors.primary),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ).paddingOnly(right: _horizontalPadding),

                    const SizedBox(height: _itemSpacing),

                    /// 🔥 Category Name
                    Text(
                      category.name ?? "",
                      style: MyTexts.medium13,
                      textAlign: TextAlign.center,
                    ).paddingOnly(right: _horizontalPadding, left: _horizontalPadding),
                  ],
                ),
              ),
            );
          });
        },
      ),
    );
  }

  /// ============================
  /// COMMON CATEGORY SECTION BUILDER
  /// ============================

  Widget tabBar({
    required String icon,
    required String name,
    required bool isMarketPlace,
    required void Function()? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          SvgPicture.asset(icon, height: 24, width: 24),
          Text(name, style: MyTexts.medium14, textAlign: TextAlign.center),
          const Gap(10),
          if (isMarketPlace)
            Container(
              height: 3,
              width: 73,
              decoration: const BoxDecoration(
                color: MyColors.primary,
                borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
              ),
            )
          else
            const SizedBox(height: 3),
        ],
      ),
    );
  }

  void _showAddAddressDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          "Add Your Address",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: const Text(
          "To view a product, please add your address first.",
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.toNamed(Routes.DELIVERY_LOCATION);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text("Add Address"),
          ),
        ],
      ),
      barrierDismissible: false,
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
