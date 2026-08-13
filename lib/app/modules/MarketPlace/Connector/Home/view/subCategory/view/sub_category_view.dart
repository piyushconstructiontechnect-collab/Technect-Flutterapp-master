import 'package:construction_technect/app/core/utils/imports.dart' hide Category;
import 'package:construction_technect/app/core/widgets/location_screen.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/hierarchy_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/view/subCategory/controller/sub_category_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/view/subCategory/view/product_details.dart';
import 'package:construction_technect/app/modules/OnBoarding/controller/on_boarding_controller.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shimmer/shimmer.dart';

class SubCategoryScreen extends StatelessWidget {
  SubCategoryScreen({super.key});

  final SubCategoryController controller = Get.find<SubCategoryController>();

  // final LocationController controllerAddress = Get.find<LocationController>();
  final CommonController commonController = Get.find();

  final controllers = Get.put(OnBoardingController());

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> args = Map<String, dynamic>.from(Get.arguments ?? {});

    final int selectedIndexFromPrev = args["selectedSubCategoryIdIndex"] ?? 0;

    final List<Category> categoryData = args["categoryData"] ?? [];

    /// 🔥 AUTO LOAD FROM PREVIOUS SCREEN
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (categoryData.isNotEmpty && selectedIndexFromPrev < categoryData.length) {
        controller.loadSubCategory(
          categoryId: categoryData[selectedIndexFromPrev].id ?? "",
          index: selectedIndexFromPrev,
          categoryName: categoryData[selectedIndexFromPrev].name ?? "",
        );
      }
      final locationController = Get.put(LocationController());

      /// 2️⃣ Fetch address API (this will also open the bottom sheet if addresses exist)
      await locationController.fetchAddresses();

      /// 3️⃣ If no addresses, ensure the bottom sheet is still opened to allow adding one
      if (locationController.userAddresses.isEmpty) {
        locationController.openLocationBottomSheet();
      }
    });

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: MyColors.lightWhite,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: MyColors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          "Construction Materials",
          style: TextStyle(fontSize: 18, color: MyColors.black, fontWeight: FontWeight.w500),
        ),
        centerTitle: true,
        // title center me chahiye to true
        actions: [
          IconButton(
            icon: Icon(Icons.more_vert, color: MyColors.black),
            onPressed: () {
              // More button action
            },
          ),
        ],
      ),
      body: Column(
        children: [
          /// 🔥 CUSTOM HEADER (REPLACES APPBAR)
          // Container(
          //   width: double.infinity,
          //   decoration: const BoxDecoration(
          //     image: DecorationImage(image: AssetImage(Asset.categoryBg), fit: BoxFit.cover),
          //   ),
          //   child: SafeArea(
          //     bottom: false,
          //     child: Padding(
          //       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          //       child: Row(
          //         children: [
          //           /// PROFILE IMAGE
          //           GestureDetector(
          //             onTap: () {
          //               Get.toNamed(Routes.ACCOUNT);
          //             },
          //             child: Obx(() {
          //               final isTeamLogin = myPref.getIsTeamLogin();
          //
          //               final profileImage = isTeamLogin
          //                   ? Get.find<CommonController>()
          //                             .profileData
          //                             .value
          //                             .data
          //                             ?.teamMember
          //                             ?.profilePhoto ??
          //                         ''
          //                   : commonController.profileData.value.data?.user?.image ?? '';
          //
          //               if (profileImage.isEmpty) {
          //                 return const Icon(
          //                   Icons.account_circle_sharp,
          //                   size: 48,
          //                   color: Colors.black,
          //                 );
          //               }
          //
          //               return ClipOval(
          //                 child: getImageView(
          //                   finalUrl: "${APIConstants.bucketUrl}$profileImage",
          //                   height: 48,
          //                   width: 48,
          //                   fit: BoxFit.cover,
          //                 ),
          //               );
          //             }),
          //           ),
          //
          //           const SizedBox(width: 12),
          //
          //           /// NAME + LOCATION
          //           Expanded(
          //             child: Column(
          //               crossAxisAlignment: CrossAxisAlignment.start,
          //               children: [
          //                 Obx(() {
          //                   final isTeamLogin = myPref.getIsTeamLogin();
          //
          //                   final firstName = isTeamLogin
          //                       ? commonController.profileData.value.data?.teamMember?.firstName ??
          //                             ''
          //                       : commonController.profileData.value.data?.user?.firstName ?? '';
          //
          //                   final lastName = isTeamLogin
          //                       ? commonController.profileData.value.data?.teamMember?.lastName ??
          //                             ''
          //                       : commonController.profileData.value.data?.user?.lastName ?? '';
          //
          //                   return Text(
          //                     '${firstName.capitalizeFirst} ${lastName.capitalizeFirst}! Connector',
          //                     maxLines: 1,
          //                     overflow: TextOverflow.ellipsis,
          //                     style: MyTexts.medium16.copyWith(
          //                       color: MyColors.fontBlack,
          //                       fontFamily: MyTexts.SpaceGrotesk,
          //                     ),
          //                   );
          //                 }),
          //
          //                 const SizedBox(height: 4),
          //
          //                 GestureDetector(
          //                   onTap: myPref.getIsTeamLogin()
          //                       ? null
          //                       : () {
          //                           if (myPref.role.val == "partner") {
          //                             Get.toNamed(Routes.MANUFACTURER_ADDRESS);
          //                           } else {
          //                             Get.toNamed(Routes.DELIVERY_LOCATION);
          //                           }
          //                         },
          //                   child: Row(
          //                     children: [
          //                       SvgPicture.asset(
          //                         Asset.location,
          //                         width: 9,
          //                         height: 12,
          //                         color: MyColors.custom('545454'),
          //                       ),
          //                       const SizedBox(width: 6),
          //                       Expanded(
          //                         child: Obx(() {
          //                           return Text(
          //                             commonController.getCurrentAddress().value,
          //                             maxLines: 1,
          //                             overflow: TextOverflow.ellipsis,
          //                             style: MyTexts.medium14.copyWith(
          //                               color: MyColors.custom('545454'),
          //                             ),
          //                           );
          //                         }),
          //                       ),
          //                       const Icon(
          //                         Icons.keyboard_arrow_down,
          //                         size: 16,
          //                         color: Colors.black54,
          //                       ),
          //                     ],
          //                   ),
          //                 ),
          //               ],
          //             ),
          //           ),
          //         ],
          //       ),
          //     ),
          //   ),
          // ),
          Container(
            height: 95,
            decoration: const BoxDecoration(color: MyColors.lightWhite),
            child: Obx(() {
              // if (controller.isLoadingSubCategories.value &&
              //     controller.subCategoryList.isEmpty) {
              //   return const Center(child: CircularProgressIndicator());
              // }

              if (controller.subCategoryList.isEmpty) {
                return const Center(
                  child: Text("No Sub Categories Found", style: TextStyle(color: Colors.grey)),
                );
              }

              return ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: controller.subCategoryList.length,
                itemBuilder: (context, index) {
                  final subCategory = controller.subCategoryList[index];

                  return Obx(() {
                    final isSelected = controller.selectedSubCategoryIndex.value == index;

                    return ClipRect(
                      child: InkWell(
                        onTap: () async {
                          controller.selectedSubCategoryIndex.value = index;
                          await controller.loadProductCategory(
                            subCategoryId: subCategory.id ?? "",
                            index: index,
                          );

                          // await controller.loadProducts(categoryId: subCategory.id, index: index);
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8.0),
                          child: Container(
                            width: 70,
                            height: 95,
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 15),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.transparent, // ✅ simple bg change
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(30),
                                topRight: Radius.circular(30),
                              ),
                              // border: Border.all(
                              //   color: isSelected ? MyColors.primary : Colors.grey.shade300,
                              // ),
                              // boxShadow: isSelected
                              //     ? [
                              //   BoxShadow(
                              //     color: Colors.black.withOpacity(0.05),
                              //     blurRadius: 6,
                              //     spreadRadius: 1,
                              //   ),
                              // ]
                              //     : [],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ClipOval(
                                  child: CachedNetworkImage(
                                    imageUrl:
                                        subCategory.image?.url ??
                                        "https://d2gs70k7hsx3xo.cloudfront.net/placeholder.png",
                                    width: 30,
                                    height: 30,
                                    fit: BoxFit.cover,

                                    /// 🔥 SHIMMER (better UX)
                                    placeholder: (context, url) => Shimmer.fromColors(
                                      baseColor: Colors.grey.shade300,
                                      highlightColor: Colors.grey.shade100,
                                      child: Container(
                                        width: 30,
                                        height: 30,
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),

                                    errorWidget: (context, url, error) => const Icon(
                                      Icons.category,
                                      color: MyColors.primary,
                                      size: 30,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 6),

                                SizedBox(
                                  width: 76,
                                  child: Text(
                                    subCategory.name ?? "",
                                    style: MyTexts.medium13.copyWith(
                                      color: isSelected ? MyColors.primary : Colors.black,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  });
                },
              );
            }),
          ),
          const SizedBox(height: 5),

          /// 🔥 MAIN CONTENT (LEFT LIST + RIGHT GRID)
          Expanded(
            child: Row(
              children: [
                /// LEFT CATEGORY LIST (🔥 FIXED)
                SizedBox(
                  width: 90,
                  child: Obx(() {
                    // ✅ Loading check
                    // if (controller.isLoadingProductCategories.value &&
                    //     controller.productList.isEmpty) {
                    //   return const Center(child: CircularProgressIndicator());
                    // }

                    // ✅ Empty check
                    if (controller.productList.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.category_outlined, color: Colors.grey, size: 30),
                            const SizedBox(height: 8),
                            Text(
                              "No Categories",
                              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: controller.productList.length,
                      itemBuilder: (context, index) {
                        final productCategory = controller.productList[index];
                        final imageUrl = productCategory.image?.url ?? "";
                        return Obx(() {
                          final isSelected = controller.selectedProductIndex.value == index;

                          return InkWell(
                            onTap: () async {
                              controller.selectedProductIndex.value = index;
                              await controller.loadProducts(
                                categoryId: productCategory.id,
                                index: index,
                              );
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              height: 90,
                              margin: const EdgeInsets.symmetric(vertical: 2),
                              padding: const EdgeInsets.all(1),
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.blue.shade50 : Colors.transparent,
                                borderRadius: const BorderRadius.only(
                                  topRight: Radius.circular(8),
                                  bottomRight: Radius.circular(8),
                                ),
                              ),
                              child: Stack(
                                children: [
                                  /// ✅ Rounded left border
                                  if (isSelected)
                                    Positioned(
                                      left: 0,
                                      top: 0,
                                      bottom: 0,
                                      child: Container(
                                        width: 7,
                                        decoration: const BoxDecoration(
                                          color: MyColors.primary,
                                          borderRadius: BorderRadius.only(
                                            topRight: Radius.circular(10), // ✅
                                            bottomRight: Radius.circular(10), // ✅
                                          ), // ✅ rounded
                                        ),
                                      ),
                                    ),

                                  /// ✅ Content
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                                          child: CachedNetworkImage(
                                            imageUrl: imageUrl.isNotEmpty
                                                ? imageUrl
                                                : "https://d2gs70k7hsx3xo.cloudfront.net/placeholder.png",
                                            fit: BoxFit.fill,

                                            /// 🔥 SHIMMER PLACEHOLDER
                                            placeholder: (context, url) => Shimmer.fromColors(
                                              baseColor: Colors.grey.shade300,
                                              highlightColor: Colors.grey.shade100,
                                              child: Container(
                                                width: double.infinity,
                                                height: double.infinity,
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                              ),
                                            ),

                                            /// ❌ ERROR
                                            errorWidget: (context, url, error) =>
                                                const Icon(Icons.category, color: MyColors.primary),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: 8),

                                      Padding(
                                        padding: const EdgeInsets.only(left: 8, right: 5),
                                        child: Text(
                                          productCategory.name ?? '',
                                          style: MyTexts.medium14,
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        });
                      },
                    );
                  }),
                ),

                /// RIGHT GRID
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              // ✅ yah add karo
                              child: SizedBox(
                                height: 35,
                                child: TextField(
                                  onChanged: (val) => controller.onChangeSearch(val),
                                  decoration: InputDecoration(
                                    hintText: "Search",
                                    hintStyle: MyTexts.medium15.copyWith(
                                      color: Colors.grey.shade500,
                                    ),
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 8,
                                    ),
                                    prefixIcon: Icon(
                                      Icons.search,
                                      color: Colors.grey.shade500,
                                      size: 14,
                                    ),
                                    // suffixIcon:
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(color: Colors.grey.shade300),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(color: Colors.grey.shade300),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(color: MyColors.primary),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            // const Spacer(),
                            const Gap(2),

                            GestureDetector(
                              onTap: () => _showTechnicalSpecsBottomSheet(context),
                              child: Container(
                                height: 36,
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.grey.shade200),
                                ),
                                child: Icon(
                                  Icons.filter_alt_outlined,
                                  color: Colors.grey.shade500,
                                  size: 20,
                                ),
                              ),
                            ),
                            const Gap(2),
                            GestureDetector(
                              onTap: () => _showRadiusPicker(context),
                              child: Container(
                                height: 36,
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.grey.shade200),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.map_outlined,
                                      size: 15,
                                      color: Colors.blueGrey.shade400,
                                    ),
                                    const SizedBox(width: 2),
                                    Obx(
                                      () => Text(
                                        controller.radiusInKm.value.isNotEmpty
                                            ? "${double.tryParse(controller.radiusInKm.value)?.toInt()}km"
                                            : "Radius",
                                        style: const TextStyle(
                                          color: Color(0xFF1B2F62),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // GestureDetector(
                            //   onTap: () {
                            //     controller.onToggleInStock(!controller.inStockOnly.value);
                            //   },
                            //   child: Obx(
                            //     () => Container(
                            //       height: 35,
                            //       padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            //       decoration: BoxDecoration(
                            //         color: controller.inStockOnly.value
                            //             ? MyColors.primary.withOpacity(0.1)
                            //             : Colors.white,
                            //         borderRadius: BorderRadius.circular(10),
                            //         border: Border.all(
                            //           color: controller.inStockOnly.value
                            //               ? MyColors.primary
                            //               : Colors.grey.shade300,
                            //         ),
                            //       ),
                            //       child: Row(
                            //         children: [
                            //           Icon(
                            //             Icons.inventory_2_outlined,
                            //             color: controller.inStockOnly.value
                            //                 ? MyColors.primary
                            //                 : Colors.grey.shade600,
                            //             size: 16,
                            //           ),
                            //           const SizedBox(width: 4),
                            //           Text(
                            //             "In Stock",
                            //             style: TextStyle(
                            //               color: controller.inStockOnly.value
                            //                   ? MyColors.primary
                            //                   : Colors.grey.shade700,
                            //               fontSize: 13,
                            //               fontWeight: FontWeight.w500,
                            //             ),
                            //           ),
                            //         ],
                            //       ),
                            //     ),
                            //   ),
                            // ),
                            const Gap(2),
                            GestureDetector(
                              onTap: () {
                                controller.isGridView.value =
                                    !controller.isGridView.value; // ✅ toggle
                              },
                              child: Container(
                                height: 35,
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: Obx(
                                  () => Row(
                                    children: [
                                      Icon(
                                        Icons.grid_view_rounded,
                                        color: controller.isGridView.value
                                            ? MyColors
                                                  .warning // ✅ grid selected
                                            : Colors.grey.shade600,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        Icons.format_list_bulleted_rounded,
                                        color: !controller.isGridView.value
                                            ? MyColors
                                                  .warning // ✅ list selected
                                            : Colors.grey.shade600,
                                        size: 16,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        // ✅ Filter chips show karo
                        Obx(() {
                          if (controller.appliedSpecFilters.isEmpty) return const SizedBox.shrink();

                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: Wrap(
                              spacing: 4,
                              runSpacing: 2,
                              children: controller.appliedSpecFilters.entries.map((entry) {
                                return Chip(
                                  label: Text(
                                    "${entry.key}: ${entry.value}",
                                    style: MyTexts.medium12,
                                  ),
                                  deleteIcon: const Icon(Icons.close, size: 14),
                                  onDeleted: () {
                                    controller.removeFilter(entry.key);
                                    // ✅ Single filter remove karo
                                    // controller.dynamicControllers[entry.key]?.clear();
                                    // controller.appliedSpecFilters.remove(entry.key);
                                    // controller.fetchInventoryList();
                                  },
                                  backgroundColor: MyColors.primary.withOpacity(0.1),
                                  side: const BorderSide(color: MyColors.primary),
                                );
                              }).toList(),
                            ),
                          );
                        }),
                        // ✅ Agar parent SingleChildScrollView hai
                        Expanded(
                          child: Obx(() {
                            // if (controller.isLoadingProducts.value &&
                            //     controller.marketplaceProducts.isEmpty) {
                            //   return const Center(
                            //     child: CircularProgressIndicator(),
                            //   );
                            // }
                            if (controller.marketplaceProducts.isEmpty) {
                              return const Center(child: Text("No products found"));
                            }
                            return controller.isGridView.value
                                ? GridView.builder(
                                    controller: controller.gridScrollController,
                                    padding: EdgeInsets.all(2.w),
                                    // shrinkWrap: true, // we are inside Expanded now so shrinkWrap is optional depends on needs
                                    // physics: const NeverScrollableScrollPhysics(), // make it scrollable
                                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2, // ✅ 2 columns
                                      crossAxisSpacing: 2.w,
                                      mainAxisSpacing: 1.h,
                                      childAspectRatio: 0.52, // ✅ height adjust karo
                                    ),
                                    itemCount:
                                        controller.marketplaceProducts.length +
                                        (controller.isLoadingProducts.value &&
                                                controller.marketplaceProducts.isNotEmpty
                                            ? 2
                                            : 0),
                                    itemBuilder: (context, index) {
                                      if (index >= controller.marketplaceProducts.length) {
                                        return const Center(child: CircularProgressIndicator());
                                      }
                                      final product = controller.marketplaceProducts[index];
                                      final imageUrl = (product.images?.isNotEmpty ?? false)
                                          ? product.images!.first.url
                                          : "";
                                      return Obx(() {
                                        // final status =
                                        //     controller.connectionStatuses[product.id] ?? 'Non';
                                        const status = "Connect";

                                        final isInWishlist = controller.wishlistIds.contains(
                                          product.id,
                                        );
                                        final double distance =
                                            Geolocator.distanceBetween(
                                              double.tryParse(controller.latitude.value) ?? 0.0,
                                              double.tryParse(controller.longitude.value) ?? 0.0,
                                              double.tryParse(product.address?.latitude ?? '0.0') ??
                                                  0.0,
                                              double.tryParse(
                                                    product.address?.longitude ?? '0.0',
                                                  ) ??
                                                  0.0,
                                            ) /
                                            1000;
                                        return _buildGridCard(
                                          distance.toInt(),
                                          companyName: product.name,
                                          address: product.address?.city ?? product.brand,
                                          price: product.price,
                                          unit: product.productDetails?.uom ?? 'unit',
                                          imageUrl: imageUrl,
                                          logoUrl:
                                              product.merchantProfile?.logo?.url ??
                                              'https://d2gs70k7hsx3xo.cloudfront.net/placeholder.png',
                                          connectionStatus: status,
                                          isInWishlist: isInWishlist,
                                          onTap: () {
                                            Get.to(
                                              () => const ProductDetailScreen(),
                                              arguments: {'inventoryId': product.id},
                                            );
                                          },
                                          onConnect: () {
                                            if (status == "Connect") {
                                              controller.showConnectConfirmationDialog(
                                                product.merchantProfileId,
                                                product.id,
                                                product.brand,
                                              );
                                            } else {
                                              const String msg = "Already product is $status";
                                              // if (status.toLowerCase() == "pending" ||
                                              //     status.toLowerCase() == "requested") {
                                              //   msg = "Pending request";
                                              // } else if (status.toLowerCase() == "connected" ||
                                              //     status.toLowerCase() == "approve") {
                                              //   msg = "Already approved";
                                              // }
                                              Get.dialog(
                                                AlertDialog(
                                                  title: const Text("Connection Status"),
                                                  content: const Text(msg),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () => Navigator.pop(context),
                                                      child: const Text("OK"),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            }
                                          },
                                          onWishlist: () => controller.toggleWishlist(product.id),
                                        );
                                      });
                                    },
                                  )
                                : ListView.builder(
                                    controller: controller.listScrollController,
                                    padding: EdgeInsets.only(top: 1.h, bottom: 8.h),
                                    itemCount:
                                        controller.marketplaceProducts.length +
                                        (controller.isLoadingProducts.value &&
                                                controller.marketplaceProducts.isNotEmpty
                                            ? 1
                                            : 0),
                                    itemBuilder: (context, index) {
                                      // if (index >=
                                      //     controller
                                      //         .marketplaceProducts
                                      //         .length) {
                                      //   return const Padding(
                                      //     padding: EdgeInsets.symmetric(
                                      //       vertical: 20,
                                      //     ),
                                      //     child: Center(
                                      //       child: CircularProgressIndicator(),
                                      //     ),
                                      //   );
                                      // }
                                      final product = controller.marketplaceProducts[index];
                                      final imageUrl = (product.images?.isNotEmpty ?? false)
                                          ? product.images!.first.url
                                          : "";
                                      return Obx(() {
                                        // final status =
                                        //     controller.connectionStatuses[product.id] ?? 'Connect';
                                        const status = "Connect";
                                        final isInWishlist = controller.wishlistIds.contains(
                                          product.id,
                                        );
                                        final double distance =
                                            Geolocator.distanceBetween(
                                              double.tryParse(controller.latitude.value) ?? 0.0,
                                              double.tryParse(controller.longitude.value) ?? 0.0,
                                              double.tryParse(product.address?.latitude ?? '0.0') ??
                                                  0.0,
                                              double.tryParse(
                                                    product.address?.longitude ?? '0.0',
                                                  ) ??
                                                  0.0,
                                            ) /
                                            1000;
                                        return _buildProductCard(
                                          distance.toInt(),
                                          companyName: product.name,
                                          address: product.address?.fullAddress ?? product.brand,
                                          price: product.price,
                                          unit: product.productDetails?.uom ?? 'unit',
                                          imageUrl: imageUrl,
                                          logoUrl:
                                              product.merchantProfile?.logo?.url ??
                                              'https://d2gs70k7hsx3xo.cloudfront.net/placeholder.png',
                                          connectionStatus: status,
                                          isInWishlist: isInWishlist,
                                          onTap: () {
                                            Get.to(
                                              () => const ProductDetailScreen(),
                                              arguments: {'inventoryId': product.id},
                                            );
                                          },
                                          onConnect: () {
                                            if (status == "Connect") {
                                              controller.showConnectConfirmationDialog(
                                                product.merchantProfileId,
                                                product.id,
                                                product.brand,
                                              );
                                            } else {
                                              const String msg = "Already product is $status";
                                              // if (status.toLowerCase() == "pending" ||
                                              //     status.toLowerCase() == "requested") {
                                              //   msg = "Pending request";
                                              // } else if (status.toLowerCase() == "connected" ||
                                              //     status.toLowerCase() == "approve") {
                                              //   msg = "Already approved";
                                              // }
                                              Get.dialog(
                                                AlertDialog(
                                                  title: const Text("Connection Status"),
                                                  content: const Text(msg),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () => Navigator.pop(context),
                                                      child: const Text("OK"),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            }
                                          },
                                          onWishlist: () => controller.toggleWishlist(product.id),
                                        );
                                      });
                                    },
                                  );
                          }),
                        ),
                        // if (controller.selectedCategoryName.isNotEmpty)
                        //   Padding(
                        //     padding: const EdgeInsets.only(bottom: 8),
                        //     child: Text(
                        //       controller.selectedCategoryName.value,
                        //       style: MyTexts.bold18, // or any title style
                        //     ),
                        //   ),
                        // Expanded(
                        //   child: GridView.builder(
                        //     itemCount: controller.subCategoryList.length,
                        //     gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        //       crossAxisCount: 2,
                        //       mainAxisSpacing: 12,
                        //       crossAxisSpacing: 12,
                        //       childAspectRatio: 0.9,
                        //     ),
                        //     itemBuilder: (context, index) {
                        //       final subCategory = controller.subCategoryList;
                        //       final item = controller.subCategoryList[index];
                        //
                        //       return GestureDetector(
                        //         onTap: () {
                        //           Get.to(
                        //             SubCategoryItemScreen(),
                        //             arguments: {
                        //               "selectedSubCategoryItemIdIndex": index ?? 0,
                        //               "subCategoryData": subCategory,
                        //             },
                        //           );
                        //         },
                        //         child: Column(
                        //           mainAxisAlignment: MainAxisAlignment.center,
                        //           children: [
                        //             Expanded(
                        //               child: Padding(
                        //                 padding: const EdgeInsets.symmetric(horizontal: 10.0),
                        //                 child: ClipOval(
                        //                   child: CachedNetworkImage(
                        //                     imageUrl:
                        //                         APIConstants.bucketUrl +
                        //                         (item.image ??
                        //                             'profile-images/1762584125856-184688724-WhatsApp Image 2025-11-08 at 12.07.08 PM.jpg'),
                        //                     fit: BoxFit.cover,
                        //                     placeholder: (context, url) =>
                        //                         const Center(child: CircularProgressIndicator()),
                        //                     errorWidget: (context, url, error) => const Icon(
                        //                       Icons.category,
                        //                       color: MyColors.primary,
                        //                     ),
                        //                   ),
                        //                 ),
                        //               ),
                        //             ),
                        //             const SizedBox(height: 8),
                        //             Text(
                        //               item.name ?? '',
                        //               style: MyTexts.medium14,
                        //               textAlign: TextAlign.center,
                        //             ),
                        //           ],
                        //         ),
                        //       );
                        //     },
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridCard(
    int distence, {

    required String companyName,
    required String address,
    required String price,
    required String unit,
    required String imageUrl,
    required String logoUrl,
    required String connectionStatus,
    required bool isInWishlist,
    required VoidCallback onConnect,
    required VoidCallback onWishlist,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ✅ Top — Logo + Name + Address + Wishlist
            Padding(
              padding: EdgeInsets.all(1.w),
              child: Row(
                children: [
                  /// Logo
                  Container(
                    width: 8.w,
                    height: 8.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: logoUrl,
                        fit: BoxFit.cover,

                        /// 🔥 SHIMMER PLACEHOLDER
                        placeholder: (context, url) => Shimmer.fromColors(
                          baseColor: Colors.grey.shade300,
                          highlightColor: Colors.grey.shade100,
                          child: Container(
                            width: 8.w,
                            height: 8.w,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),

                        /// ❌ ERROR
                        errorWidget: (context, url, error) => const Icon(Icons.business, size: 16),
                      ),
                    ),
                  ),

                  SizedBox(width: 2.w),

                  /// Name + Address
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          companyName,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF1A1A2E),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          address,
                          style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.w),
              child: Column(
                children: [
                  /// Price
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Ex factory Price",
                            style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                          ),
                          Text(
                            "₹$price/$unit",
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1A1A2E),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  SizedBox(height: 0.5.h),

                  /// Rating + Distance
                  Row(
                    children: [
                      Text(
                        "${distence}Km",
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      const Gap(8),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                          SizedBox(width: 1.w),
                          Text(
                            "4.3k",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 0.5.h),
                ],
              ),
            ),

            /// ✅ Middle — Product Image
            Stack(
              children: [
                GestureDetector(
                  onTap: onTap,
                  child: ClipRRect(
                    child: CachedNetworkImage(
                      imageUrl: imageUrl,
                      width: double.infinity,
                      height: 11.h,
                      fit: BoxFit.cover,

                      /// 🔥 SHIMMER PLACEHOLDER
                      placeholder: (context, url) => Shimmer.fromColors(
                        baseColor: Colors.grey.shade300,
                        highlightColor: Colors.grey.shade100,
                        child: Container(width: double.infinity, height: 11.h, color: Colors.white),
                      ),

                      /// ❌ ERROR
                      errorWidget: (context, url, error) => Container(
                        width: double.infinity,
                        height: 11.h,
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.image, size: 30),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 3,
                  top: 3,
                  child: GestureDetector(
                    onTap: onWishlist,
                    child: Icon(
                      isInWishlist ? Icons.favorite : Icons.favorite_border,
                      color: isInWishlist ? Colors.red : Colors.grey.shade400,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),

            /// ✅ Bottom — Price + Rating + Distance + Connect
            Padding(
              padding: EdgeInsets.all(2.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// ✅ Connect Button
                  GestureDetector(
                    onTap: onConnect,
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(vertical: 1.h),
                      decoration: BoxDecoration(
                        color: connectionStatus == 'Connect' ? Colors.white : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade400),
                      ),
                      child: Center(
                        child: Text(
                          connectionStatus,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: connectionStatus == 'Connect'
                                ? const Color(0xFF1A1A2E)
                                : Colors.grey,
                          ),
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
    );
  }

  Widget _buildProductCard(
    int distence, {
    required String companyName,
    required String address,
    required String price,
    required String unit,
    required String imageUrl,
    required String logoUrl,
    required String connectionStatus,
    required bool isInWishlist,
    required VoidCallback onConnect,
    required VoidCallback onWishlist,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            /// ✅ Left Image
            Stack(
              children: [
                GestureDetector(
                  onTap: onTap,
                  child: ClipRRect(
                    // borderRadius: const BorderRadius.only(
                    //   topLeft: Radius.circular(12),
                    //   bottomLeft: Radius.circular(12),
                    // ),
                    child: CachedNetworkImage(
                      imageUrl: imageUrl,
                      width: 20.w,
                      height: 12.h,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Shimmer.fromColors(
                        baseColor: Colors.grey.shade300,
                        highlightColor: Colors.grey.shade100,
                        child: Container(width: 20.w, height: 12.h, color: Colors.white),
                      ),
                      errorWidget: (context, url, error) => Container(color: Colors.grey.shade200),
                    ),
                  ),
                ),
                Positioned(
                  right: 3,
                  top: 3,
                  child: GestureDetector(
                    onTap: onWishlist,
                    child: Padding(
                      padding: const EdgeInsets.only(),
                      child: Icon(
                        isInWishlist ? Icons.favorite : Icons.favorite_border,
                        color: isInWishlist ? Colors.red : Colors.grey.shade400,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            /// ✅ Right Content
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Company Name + Logo + Wishlist Heart
                    Row(
                      children: [
                        /// Logo
                        Container(
                          width: 8.w,
                          height: 8.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: ClipOval(
                            child: CachedNetworkImage(
                              imageUrl: logoUrl,
                              fit: BoxFit.cover,
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.business, size: 16),
                            ),
                          ),
                        ),

                        SizedBox(width: 2.w),

                        /// Name + Address
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                companyName,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w400,
                                  color: Color(0xFF1A1A2E),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                address,
                                style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),

                        /// ❤️ Wishlist Heart Button
                      ],
                    ),

                    SizedBox(height: 0.8.h),

                    // /// Rating + Distance
                    Row(
                      children: [
                        Text(
                          "${distence}Km",
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        const Gap(8),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                            SizedBox(width: 1.w),
                            Text(
                              "4.3k",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 0.8.h),

                    /// Price + Connect Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Ex factory Price",
                              style: TextStyle(fontSize: 9, color: Colors.grey.shade500),
                            ),
                            Text(
                              "₹$price/$unit",
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1A1A2E),
                              ),
                            ),
                          ],
                        ),

                        /// Connect Button
                        GestureDetector(
                          onTap: onConnect,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 0.8.h),
                            decoration: BoxDecoration(
                              color: connectionStatus == 'Connect'
                                  ? Colors.white
                                  : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade400),
                            ),
                            child: Text(
                              connectionStatus,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: connectionStatus == 'Connect'
                                    ? const Color(0xFF1A1A2E)
                                    : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTechnicalSpecsBottomSheet(BuildContext context) {
    Get.bottomSheet(
      Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),

            /// Drag Handle
            Container(
              height: 4,
              width: 40,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            const SizedBox(height: 12),

            /// Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Filter", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),

            const Divider(),

            /// 🔥 SMOOTH LIST
            Expanded(
              child: Obx(
                () => ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.filters.length,
                  itemBuilder: (context, index) {
                    final filter = controller.filters[index];
                    return _specTile(context, filter);
                  },
                ),
              ),
            ),

            /// Buttons
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        controller.clearSpecFilters();
                        Navigator.pop(context);
                      },
                      child: const Text("Clear", style: TextStyle(color: MyColors.primary)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MyColors.primary, // ✅ BG color
                        foregroundColor: Colors.white, // ✅ Text color
                      ),
                      onPressed: () {
                        controller.applySpecFilters();
                        Navigator.pop(context);
                      },
                      child: const Text("Apply"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  /// ---------------- TILE ----------------
  Widget _specTile(BuildContext context, DynamicFilter filter) {
    final key = filter.filterName;
    if (key == null) return const SizedBox();

    final textController = controller.dynamicControllers[key];
    if (textController == null) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () => _showSpecInput(context, filter),
        child: ValueListenableBuilder<TextEditingValue>(
          valueListenable: textController,
          builder: (context, valueList, _) {
            final value = valueList.text;

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          filter.filterLabel ?? "",
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        if (value.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              "$value ${filter.unit ?? ''}",
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// ---------------- INPUT ----------------
  void _showSpecInput(BuildContext context, DynamicFilter filter) {
    final key = filter.filterName!;
    final controllerField = controller.dynamicControllers[key]!;

    final isDropdown = (filter.filterOptions ?? []).isNotEmpty;

    /// ✅ Dropdown (SMOOTH)
    if (isDropdown) {
      Get.dialog(
        Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: filter.filterOptions!.length,
            itemBuilder: (context, index) {
              final item = filter.filterOptions![index];

              return ListTile(
                title: Text(item),
                onTap: () {
                  controllerField.text = item;
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
      );
    }
    /// ✅ Input (SMOOTH)
    else {
      Get.dialog(
        AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            "Enter ${filter.filterLabel}",
            style: const TextStyle(color: MyColors.primary, fontWeight: FontWeight.w600),
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controllerField,
                keyboardType: filter.filterType == "number"
                    ? TextInputType.number
                    : TextInputType.text,
                decoration: InputDecoration(
                  hintText: "Enter value",

                  filled: true,
                  fillColor: Colors.grey.shade100,

                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),

                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),

                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: MyColors.primary, width: 1.5),
                  ),
                ),
              ),
            ],
          ),

          actionsPadding: const EdgeInsets.only(right: 12, bottom: 10),

          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: Text("Cancel", style: TextStyle(color: Colors.grey.shade600)),
            ),
            ElevatedButton(
              onPressed: () => Get.back(),
              style: ElevatedButton.styleFrom(
                backgroundColor: MyColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text("Done", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }
  }

  // void _showTechnicalSpecsBottomSheet(BuildContext context) {
  //   Get.bottomSheet(
  //     Container(
  //       constraints: BoxConstraints(
  //         maxHeight: MediaQuery.of(context).size.height * 0.85,
  //       ),
  //       decoration: const BoxDecoration(
  //         color: Colors.white,
  //         borderRadius: BorderRadius.only(
  //           topLeft: Radius.circular(20),
  //           topRight: Radius.circular(20),
  //         ),
  //       ),
  //       child: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           // ✅ Drag Handle
  //           const SizedBox(height: 12),
  //           Container(
  //             height: 4,
  //             width: 40,
  //             decoration: BoxDecoration(
  //               color: Colors.grey.shade300,
  //               borderRadius: BorderRadius.circular(10),
  //             ),
  //           ),
  //           const SizedBox(height: 12),
  //
  //           // ✅ Header
  //           Padding(
  //             padding: const EdgeInsets.symmetric(horizontal: 16),
  //             child: Row(
  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //               children: [
  //                 Text(
  //                   "Filter",
  //                   style: MyTexts.bold18,
  //                 ),
  //                 IconButton(
  //                   icon: const Icon(Icons.close),
  //                   onPressed: () => Get.back(),
  //                 ),
  //               ],
  //             ),
  //           ),
  //           const Divider(),
  //
  //           // ✅ Scrollable Content
  //           Expanded(
  //             child: SingleChildScrollView(
  //               padding: const EdgeInsets.all(16),
  //               child: Form(
  //                 key: controller.formKey1,
  //                 child: Obx(
  //                       () => Column(
  //                     crossAxisAlignment: CrossAxisAlignment.start,
  //                     children: controller.filters.map((filter) {
  //                       return _specTile(context, filter); // ✅ same method
  //                     }).toList(),
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           ),
  //
  //           // ✅ Apply Button
  //           Padding(
  //             padding: const EdgeInsets.all(16),
  //             child: Row(
  //               children: [
  //                 Expanded(
  //                   child: OutlinedButton(
  //                     onPressed: () {
  //                       // ✅ Clear all specs
  //                       // controller.dynamicControllers.forEach((key, ctrl) {
  //                       //   ctrl.clear();
  //                       // });
  //                       controller.clearSpecFilters();
  //                       Navigator.pop(context);
  //                       Get.back();
  //                     },
  //                     style: OutlinedButton.styleFrom(
  //                       padding: const EdgeInsets.symmetric(vertical: 14),
  //                       side: BorderSide(color: MyColors.primary),
  //                       shape: RoundedRectangleBorder(
  //                         borderRadius: BorderRadius.circular(12),
  //                       ),
  //                     ),
  //                     child: Text(
  //                       "Clear",
  //                       style: MyTexts.medium16.copyWith(color: MyColors.primary),
  //                     ),
  //                   ),
  //                 ),
  //                 const SizedBox(width: 16),
  //                 Expanded(
  //                   child: ElevatedButton(
  //                     onPressed: () {
  //                       // Get.back();
  //                       Navigator.pop(context);
  //                       controller.applySpecFilters();
  //                     }, // ✅ apply
  //                     style: ElevatedButton.styleFrom(
  //                       backgroundColor: MyColors.primary,
  //                       padding: const EdgeInsets.symmetric(vertical: 14),
  //                       shape: RoundedRectangleBorder(
  //                         borderRadius: BorderRadius.circular(12),
  //                       ),
  //                     ),
  //                     child: Text(
  //                       "Apply",
  //                       style: MyTexts.medium16.copyWith(color: Colors.white),
  //                     ),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //
  //           const SizedBox(height: 8),
  //         ],
  //       ),
  //     ),
  //     isScrollControlled: true,
  //   );
  // }
  // Widget _buildStep3(BuildContext context) {
  //   return SingleChildScrollView(
  //     padding: const EdgeInsets.all(16),
  //     child: Form(
  //       key: controller.formKey1,
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Text(
  //             "Technical Specifications",
  //             style: MyTexts.medium16.copyWith(color: MyColors.black),
  //           ),
  //           const Gap(12),
  //           Obx(
  //                 () => Column(
  //               children: controller.filters.map((filter) {
  //                 return _specTile(context, filter);
  //               }).toList(),
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // Widget _specTile(BuildContext context, DynamicFilterData filter) {
  //   final key = filter.filterName?.trim();
  //   if (key == null) return const SizedBox.shrink();
  //
  //   final title = filter.filterLabel ?? key;
  //   final textController = controller.dynamicControllers[key];
  //
  //   if (textController == null) return const SizedBox.shrink();
  //
  //   return ValueListenableBuilder<TextEditingValue>(
  //     valueListenable: textController,
  //     builder: (context, currentVal, child) {
  //       final value = currentVal.text;
  //
  //       return GestureDetector(
  //         onTap: () => _showSpecInput(context, filter),
  //         child: Container(
  //           margin: const EdgeInsets.only(bottom: 16),
  //           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
  //           decoration: BoxDecoration(
  //             color: MyColors.grayF7,
  //             borderRadius: BorderRadius.circular(12),
  //             border: Border.all(color: MyColors.grayEA),
  //           ),
  //           child: Row(
  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //             children: [
  //               Expanded(
  //                 child: Column(
  //                   crossAxisAlignment: CrossAxisAlignment.start,
  //                   children: [
  //                     Text(
  //                       title,
  //                       style: MyTexts.medium15.copyWith(color: MyColors.primary),
  //                     ),
  //                     if (value.isNotEmpty)
  //                       Padding(
  //                         padding: const EdgeInsets.only(top: 4),
  //                         child: Text(
  //                           "$value ${filter.unit ?? ''}",
  //                           style: MyTexts.regular14.copyWith(
  //                             color: MyColors.gray54,
  //                           ),
  //                         ),
  //                       ),
  //                   ],
  //                 ),
  //               ),
  //               const Icon(Icons.keyboard_arrow_down, color: MyColors.gray54),
  //             ],
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }
  // void _showSpecInput(BuildContext context, DynamicFilterData filter) {
  //   final key = filter.filterName?.trim();
  //   if (key == null) return;
  //
  //   final controllerField = controller.dynamicControllers[key];
  //   if (controllerField == null) return;
  //
  //   final isDropdown = (filter.filterOptions ?? []).isNotEmpty;
  //
  //   if (isDropdown) {
  //     Get.bottomSheet(
  //       Container(
  //         padding: const EdgeInsets.all(16),
  //         decoration: const BoxDecoration(
  //           color: Colors.white,
  //           borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  //         ),
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             Text(
  //               "Select ${filter.filterLabel ?? key}",
  //               style: MyTexts.bold16,
  //             ),
  //             const Gap(16),
  //             Flexible(
  //               child: ListView.builder(
  //                 shrinkWrap: true,
  //                 itemCount: filter.filterOptions!.length,
  //                 itemBuilder: (context, index) {
  //                   final item = filter.filterOptions![index];
  //
  //                   return ListTile(
  //                     title: Text(item),
  //                     onTap: () {
  //                       controllerField.text = item;
  //                       Get.back();
  //                     },
  //                   );
  //                 },
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     );
  //   } else {
  //     Get.bottomSheet(
  //       Container(
  //         padding: const EdgeInsets.all(16),
  //         decoration: const BoxDecoration(
  //           color: Colors.white,
  //           borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  //         ),
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             Text(
  //               "Enter ${filter.filterLabel ?? key}",
  //               style: MyTexts.bold16,
  //             ),
  //             const Gap(16),
  //             CommonTextField(
  //               controller: controllerField,
  //               hintText: "Enter value",
  //               keyboardType: filter.filterType == "number"
  //                   ? TextInputType.number
  //                   : TextInputType.text,
  //               autofocus: true,
  //             ),
  //             const Gap(20),
  //             RoundedButton(
  //               buttonName: "Done",
  //               onTap: () => Get.back(),
  //             ),
  //             const Gap(20),
  //           ],
  //         ),
  //       ),
  //     );
  //   }
  // }

  // void _showFilterBottomSheet(BuildContext context) {
  //   Get.bottomSheet(
  //     Container(
  //       constraints: BoxConstraints(
  //         maxHeight: MediaQuery.of(context).size.height * 0.65,
  //       ),
  //       padding: const EdgeInsets.all(16),
  //       decoration: const BoxDecoration(
  //         color: Colors.white,
  //         borderRadius: BorderRadius.only(
  //           topLeft: Radius.circular(20),
  //           topRight: Radius.circular(20),
  //         ),
  //       ),
  //       child: SingleChildScrollView(
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             Row(
  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //               children: [
  //                 Text("Filters", style: MyTexts.bold18),
  //                 IconButton(icon: const Icon(Icons.close), onPressed: () => Get.back()),
  //               ],
  //             ),
  //             const Divider(),
  //             // In Stock Only Toggle
  //             Obx(
  //               () => SwitchListTile(
  //                 title: const Text("In Stock Only"),
  //                 value: controller.inStockOnly.value,
  //                 onChanged: (val) {
  //                   controller.onToggleInStock(val);
  //                 },
  //               ),
  //             ),
  //             const Divider(),
  //             // Brand
  //             Text("Brand", style: MyTexts.medium14),
  //             const SizedBox(height: 8),
  //             TextField(
  //               decoration: InputDecoration(
  //                 hintText: 'Enter brand',
  //                 border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
  //                 contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  //               ),
  //               onChanged: (val) => controller.selectedBrand.value = val,
  //               // you would pre-fill this controller in reality if using TextEditingController
  //             ),
  //             const SizedBox(height: 16),
  //             // Radius
  //             Text("Radius (Km)", style: MyTexts.medium14),
  //             const SizedBox(height: 8),
  //             Obx(
  //               () => DropdownButtonFormField<String>(
  //                 initialValue: controller.radiusInKm.value.isEmpty
  //                     ? null
  //                     : controller.radiusInKm.value,
  //                 hint: const Text("Select Radius"),
  //                 decoration: InputDecoration(
  //                   border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
  //                   contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  //                 ),
  //                 items: ['5', '10', '25', '50'].map((String val) {
  //                   return DropdownMenuItem<String>(value: val, child: Text("$val Km"));
  //                 }).toList(),
  //                 onChanged: (val) {
  //                   if (val != null) {
  //                     controller.radiusInKm.value = val;
  //                   }
  //                 },
  //               ),
  //             ),
  //             const SizedBox(height: 16),
  //             // Minimum and Maximum Price
  //             Row(
  //               children: [
  //                 Expanded(
  //                   child: Column(
  //                     crossAxisAlignment: CrossAxisAlignment.start,
  //                     children: [
  //                       Text("Min Price", style: MyTexts.medium14),
  //                       const SizedBox(height: 8),
  //                       TextField(
  //                         keyboardType: TextInputType.number,
  //                         decoration: InputDecoration(
  //                           hintText: '₹0',
  //                           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
  //                           contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  //                         ),
  //                         onChanged: (val) => controller.minPrice.value = val,
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //                 const SizedBox(width: 16),
  //                 Expanded(
  //                   child: Column(
  //                     crossAxisAlignment: CrossAxisAlignment.start,
  //                     children: [
  //                       Text("Max Price", style: MyTexts.medium14),
  //                       const SizedBox(height: 8),
  //                       TextField(
  //                         keyboardType: TextInputType.number,
  //                         decoration: InputDecoration(
  //                           hintText: '₹Max',
  //                           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
  //                           contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  //                         ),
  //                         onChanged: (val) => controller.maxPrice.value = val,
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ],
  //             ),
  //             const SizedBox(height: 24),
  //             // Buttons
  //             Row(
  //               children: [
  //                 Expanded(
  //                   child: OutlinedButton(
  //                     onPressed: () {
  //                       controller.clearFilters();
  //                       Get.back();
  //                     },
  //                     child: const Text("Clear All"),
  //                   ),
  //                 ),
  //                 const SizedBox(width: 16),
  //                 Expanded(
  //                   child: ElevatedButton(
  //                     style: ElevatedButton.styleFrom(backgroundColor: MyColors.primary),
  //                     onPressed: () {
  //                       controller.applyFilters();
  //                       Get.back();
  //                     },
  //                     child: const Text("Apply", style: TextStyle(color: Colors.white)),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //             const SizedBox(height: 16),
  //           ],
  //         ),
  //       ),
  //     ),
  //     isScrollControlled: true,
  //   );
  // }
  void _showRadiusPicker(BuildContext context) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Search Radius", style: MyTexts.medium18.copyWith(color: Colors.black)),
            const SizedBox(height: 20),
            Obx(
              () => Column(
                children: [
                  Slider(
                    value: double.tryParse(controller.radiusInKm.value) ?? 5.0,
                    min: 1,
                    max: 1000,
                    divisions: 99,
                    label: "${double.tryParse(controller.radiusInKm.value)?.toInt() ?? 5} km",
                    activeColor: const Color(0xFF1B2F62),
                    onChanged: (val) {
                      // controller.updateFilter(radiusInKm: val.toInt());
                      controller.radiusInKm.value = val.toString();
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("1 km", style: MyTexts.regular12),
                        Text(
                          "${double.tryParse(controller.radiusInKm.value)?.toInt() ?? 500} km",
                          style: MyTexts.medium14.copyWith(color: const Color(0xFF1B2F62)),
                        ),
                        Text("1000 km", style: MyTexts.regular12),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B2F62),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  controller.loadProductsWithRadius();
                  Navigator.pop(context);
                },
                child: const Text("Done", style: TextStyle(color: Colors.white)),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
