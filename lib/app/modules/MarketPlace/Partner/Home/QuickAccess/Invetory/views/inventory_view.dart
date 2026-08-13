import 'package:construction_technect/app/core/utils/common_appbar.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/QuickAccess/Invetory/controllers/inventory_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/QuickAccess/Invetory/model/inventory_item_model.dart';

class InventoryView extends GetView<InventoryController> {
  const InventoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return LoaderWrapper(
      isLoading: controller.isLoading,
      child: GestureDetector(
        onTap: hideKeyboard,
        child: Scaffold(
          backgroundColor: MyColors.white,
          appBar: CommonAppBar(
            title: Text('Manage Inventory', style: MyTexts.bold18),
            isCenter: false,
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Search Bar ────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: CommonTextField(
                  controller: controller.searchController,
                  onChange: (val) => controller.onSearchChanged(val),
                  borderRadius: 12,
                  hintText: 'Search product or category',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Colors.grey,
                    size: 20,
                  ),
                  suffixIcon: Obx(
                    () => controller.searchQuery.value.isNotEmpty
                        ? GestureDetector(
                            onTap: () {
                              controller.searchController.clear();
                              controller.onSearchChanged('');
                            },
                            child: const Icon(
                              Icons.close,
                              color: Colors.grey,
                              size: 18,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ),

              // ─── Category Tabs ─────────────────────────────────────
              _buildCategoryTabs(),
              const SizedBox(height: 12),

              // ─── In Stock Filter ──────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Text(
                      "In stock only",
                      style: MyTexts.medium14.copyWith(
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const Spacer(),
                    Obx(
                      () => SizedBox(
                        height: 24,
                        width: 44,
                        child: Switch(
                          value: controller.inStockOnly.value,
                          onChanged: (val) => controller.toggleInStock(val),
                          activeColor: Colors.white,
                          activeTrackColor: const Color(0xFF1B2F62),
                          inactiveThumbColor: Colors.white,
                          inactiveTrackColor: Colors.grey.shade300,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ─── Inventory List ────────────────────────────────────
              Expanded(
                child: Obx(() {
                  // Trigger update on filteredItems or searchQuery
                  final items = controller.filteredItems;
                  final query = controller.searchQuery.value;

                  if (items.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 64,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            query.isEmpty
                                ? 'No inventory items available'
                                : 'No items found matching "$query"',
                            style: MyTexts.medium14.copyWith(
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      return _buildInventoryCard(items[index]);
                    },
                  );
                }),
              ),
            ],
          ),
          floatingActionButton: _buildAddNewButton(context),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
        ),
      ),
    );
  }

  Widget _buildCategoryTabs() {

    return SizedBox(
      height: 40,
      child: Obx(() {
        final selected = controller.selectedStatus.value;
        return ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: controller.inventoryTabs.length,
          itemBuilder: (context, index) {
            // final tab = tabs[index];
            final tab = controller.inventoryTabs[index];
            final isSelected = selected == tab['value'];
            return GestureDetector(
              onTap: () => controller.setInventoryType(tab['value']!),
              child: Container(
                margin: const EdgeInsets.only(right: 24),
                decoration: BoxDecoration(
                  border: isSelected
                      ? const Border(
                          bottom: BorderSide(
                            color: Color(0xFF1B2F62),
                            width: 2,
                          ),
                        )
                      : null,
                ),
                child: Text(
                  tab['label']!,
                  style: TextStyle(
                    color: isSelected ? Colors.black : Colors.grey.shade600,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildInventoryCard(InventoryItem item) {
    return GestureDetector(
      onTap: () {
        Get.toNamed(Routes.INVENTORY_DETAILS, arguments: {'item': item});
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Circular Image
            Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(shape: BoxShape.circle),
              child: ClipOval(
                child: CachedNetworkImage(
                  imageUrl:
                      (item.images != null &&
                          item.images!.isNotEmpty &&
                          item.images!.first.s3Url?.isNotEmpty == true)
                      ? item.images!.first.s3Url!
                      : "https://d2gs70k7hsx3xo.cloudfront.net/placeholder.png",
                  fit: BoxFit.cover,
                  errorWidget: (_, _, _) => ColoredBox(
                    color: Colors.grey.shade200,
                    child: const Icon(
                      Icons.image,
                      color: Colors.grey,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Details Section
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.name ?? 'Unnamed',
                          style: MyTexts.bold13.copyWith(
                            color: Colors.black,
                            fontWeight: FontWeight.w400,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      if (item.isApproved)
                        const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 16,
                        ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          Get.toNamed(
                            Routes.INVENTORY_DETAILS,
                            arguments: {'item': item},
                          )?.then((result) {
                            if (result == true) controller.fetchInventoryList();
                          });
                        },
                        child: Icon(
                          Icons.visibility_outlined,
                          color: Colors.grey.shade600,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () {
                          final currentType = item.inventoryType ?? "material";
                          if (currentType == "product" ||
                              currentType == "material") {
                            Get.toNamed(
                              Routes.ADD_PRODUCT,
                              arguments: {
                                'isEdit': true,
                                'product': item.toProduct(),
                                'inventoryType': currentType,
                              },
                            )?.then((result) {
                              if (result == true) {
                                controller.fetchInventoryList();
                              }
                            });
                          } else {
                            Get.toNamed(
                              Routes.ADD_GENERIC,
                              arguments: {
                                'isEdit': true,
                                'product': item.toProduct(),
                                'inventoryType': currentType,
                              },
                            )?.then((result) {
                              if (result == true) {
                                controller.fetchInventoryList();
                              }
                            });
                          }
                        },
                        child: Icon(
                          Icons.edit_outlined,
                          color: Colors.grey.shade600,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () {
                          Get.defaultDialog(
                            title: "Delete",
                            middleText: "Are you sure you want to delete this item?",

                            /// ✅ Custom Buttons
                            actions: [
                              Row(
                                children: [
                                  /// Cancel Button
                                  Expanded(
                                    child: OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        backgroundColor: MyColors.primary, // primary color
                                        side: const BorderSide(color: MyColors.primary), // border
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                      ),
                                      onPressed: () {
                                        Get.back();
                                      },
                                      child: const Text(
                                        "Cancel",
                                        style: TextStyle(color: Colors.white), // white text
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 10),

                                  /// Delete Button
                                  Expanded(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                      ),
                                      onPressed: () {
                                        Get.back();
                                        controller.removeService(item.id??'');
                                      },
                                      child: const Text(
                                        "Delete",
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                        child: Icon(
                          Icons.delete_outline,
                          color: Colors.grey.shade600,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    "CTM - #001", // Placeholder for ID/Code
                    style: MyTexts.medium12.copyWith(color: MyColors.primary),
                  ),
                  // const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: "Ex factory  ",
                                  style: MyTexts.regular13.copyWith(
                                    color: Colors.grey,
                                  ),
                                ),
                                TextSpan(
                                  text: "Price ₹${item.price ?? '0'}/ unit",
                                  style: MyTexts.medium12.copyWith(
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: "   |   Qty  ",
                                  style: MyTexts.regular12.copyWith(
                                    color: Colors.grey,
                                  ),
                                ),
                                TextSpan(
                                  text: "${item.stock ?? '0'}/Tons",
                                  style: MyTexts.medium12.copyWith(
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Row(
                      //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      //   children: [
                      //     Text(
                      //       "In stock",
                      //       style: MyTexts.medium13.copyWith(color: Colors.black),
                      //     ),
                      //     Gap(5),
                      //     SizedBox(
                      //       height: 24,
                      //       width: 40,
                      //       child: Switch(
                      //         value: (item.stock ?? 0) > 0,
                      //         onChanged: (val) {},
                      //         activeColor: Colors.white,
                      //         activeTrackColor: const Color(0xFFFFE082),
                      //         // Yellowish track from image
                      //         inactiveThumbColor: Colors.white,
                      //         inactiveTrackColor: Colors.grey.shade300,
                      //       ),
                      //     ),
                      //   ],
                      // ),
                    ],
                  ),

                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddNewButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: () {
            if (Get.find<CommonController>().checkGuestAndRedirect(context)) return;
            final currentType = controller.selectedStatus.value;
            if (currentType == "product" ||
                currentType == "material"
                ) {
              Get.toNamed(
                Routes.ADD_PRODUCT,
                arguments: {'inventoryType': currentType},
              )?.then((result) {
                if (result == true) controller.fetchInventoryList();
              });
            } else {
              Get.toNamed(
                Routes.ADD_GENERIC,
                arguments: {'inventoryType': currentType},
              )?.then((result) {
                if (result == true) controller.fetchInventoryList();
              });
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1B2F62),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            elevation: 0,
          ),
          child: const Text(
            "Add New +",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
