import 'package:construction_technect/app/core/utils/common_appbar.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/QuickAccess/Invetory/InventoryDetail/controllers/inventory_detail_controller.dart';

class InventoryDetailView extends GetView<InventoryDetailController> {
  const InventoryDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return LoaderWrapper(
      isLoading: controller.isLoading,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: CommonAppBar(
          title: Text('Inventory Details', style: MyTexts.bold18),
          isCenter: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.black87),
              onPressed: controller.onEditItem,
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.black87),
              onPressed: () {
                // Show confirmation dialogue
                Get.defaultDialog(
                  title: 'Delete Item',
                  middleText: 'Are you sure you want to delete this item?',
                  textCancel: 'Cancel',
                  textConfirm: 'Delete',
                  confirmTextColor: Colors.white,
                  onConfirm: () {
                    // close dialog
                    controller.onDeleteItem();
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Center(
                child: Column(
                  children: [
                    Text(
                      (controller.item.name ?? 'Unnamed Item').toUpperCase(),
                      style: MyTexts.bold20.copyWith(color: MyColors.black),
                    ),
                    Text(
                      "Product ID - ${controller.item.inventorySKU ?? 'N/A'}",
                      style: MyTexts.regular12.copyWith(color: MyColors.primary, height: 1.5),
                    ),
                  ],
                ),
              ),
              const Gap(20),

              // Horizontal Image Gallery
              _buildImageGallery(),
              const Gap(24),

              // Stat Cards Row
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      image: Asset.material,
                      title: "Brand",
                      subtitle: controller.item.brand ?? "N/A",
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: _buildStatCard(
                      title: "Ex-factory Price",
                      subtitle: "₹${controller.item.price ?? '0'}",
                      bottomText: "${controller.item.gstPercentage ?? '0'}% GST",
                    ),
                  ),
                  const Gap(12),
                  Expanded(child: _buildInStockCard()),
                ],
              ),
              const Gap(24),

              // Detailed Specifications List
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: MyColors.grayF7),
                ),
                child: Column(
                  children: [
                    _buildDetailRow(
                      Asset.Locationon,
                      "Shipping Addr...",
                      controller.item.address?.fullAddress ?? "N/A",
                    ),
                    _buildDetailRow(
                      Asset.category,
                      "Category Product",
                      controller.item.categoryProductName,
                    ),
                    _buildDetailRow(Asset.check, "Brand", controller.item.brand),
                    _buildDetailRow(
                      Asset.analysis,
                      "Ex Factory Price",
                      "₹${controller.item.price ?? '0'}",
                    ),
                    _buildDetailRow(
                      Asset.cs,
                      "GST (%)",
                      "${controller.item.gstPercentage ?? '0'}%",
                    ),
                    _buildDetailRow(
                      Asset.report,
                      "GST Price",
                      "₹${controller.item.gstAmount ?? '0'}",
                    ),
                    _buildDetailRow(Asset.todo, "Final Price", controller.item.formattedPrice),

                    if (controller.item.productDetails != null) ...[
                      _buildDetailRow(Asset.analysis, "UOM", controller.item.productDetails!.uom),
                      _buildDetailRow(Asset.inventory, "UOC", controller.item.productDetails!.uoc),
                      _buildDetailRow(
                        Asset.inventory,
                        "Warehouse Type",
                        controller.item.productDetails!.warehouseDetails,
                      ),
                      _buildDetailRow(
                        Asset.material,
                        "Shape",
                        controller.item.productDetails!.shape,
                      ),
                      _buildDetailRow(
                        Asset.material,
                        "Texture",
                        controller.item.productDetails!.texture,
                      ),
                      _buildDetailRow(
                        Asset.material,
                        "Colour",
                        controller.item.productDetails!.colour,
                      ),
                      _buildDetailRow(Asset.material, "Size", controller.item.productDetails!.size),
                      _buildDetailRow(
                        Asset.analysis,
                        "Fineness Modules",
                        controller.item.productDetails!.finenessModules,
                      ),
                      _buildDetailRow(
                        Asset.analysis,
                        "Specific Gravity",
                        controller.item.productDetails!.specificGravity?.toString(),
                      ),
                      _buildDetailRow(
                        Asset.analysis,
                        "Bulk Density",
                        controller.item.productDetails!.bulkDensity?.toString(),
                      ),
                      _buildDetailRow(
                        Asset.analysis,
                        "Water Absorption",
                        controller.item.productDetails!.waterAbsorption?.toString(),
                      ),
                      _buildDetailRow(
                        Asset.analysis,
                        "Moisture Content",
                        controller.item.productDetails!.moistureContent?.toString(),
                      ),
                      _buildDetailRow(
                        Asset.analysis,
                        "Clay Dust Content",
                        controller.item.productDetails!.clayDustContent?.toString(),
                      ),
                      _buildDetailRow(
                        Asset.analysis,
                        "Silt Content",
                        controller.item.productDetails!.siltContent?.toString(),
                      ),
                      _buildDetailRow(
                        Asset.construction,
                        "Machine Type",
                        controller.item.productDetails!.machineType,
                      ),
                    ],

                    _buildDetailRow(Asset.report, "Description", controller.item.description),
                    if (controller.item.productDetails?.note?.isNotEmpty == true)
                      _buildDetailRow(Asset.todo, "Note", controller.item.productDetails!.note),
                  ],
                ),
              ),
              const Gap(20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageGallery() {
    final images = controller.item.images;
    if (images == null || images.isEmpty) {
      return Container(
        width: double.infinity,
        height: 180,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: MyColors.grayEA),
        ),
        child: const Center(child: Icon(Icons.image, size: 50, color: Colors.grey)),
      );
    }

    return SizedBox(
      height: 180,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        separatorBuilder: (context, index) => const Gap(12),
        itemBuilder: (context, index) {
          final imageUrl = images[index].s3Url ?? '';
          return GestureDetector(
            onTap: () => _openImageDialog(imageUrl),
            child: Container(
              width: 150,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: MyColors.grayEA),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: imageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        errorWidget: (_, _, _) =>
                            const Center(child: Icon(Icons.image, color: Colors.grey)),
                      )
                    : const Center(child: Icon(Icons.image, color: Colors.grey)),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard({
    String? image,
    required String title,
    required String subtitle,
    String? bottomText,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MyColors.grayEA),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (image != null) ...[SvgPicture.asset(image, height: 24, width: 24), const Gap(8)],
              Expanded(
                child: Text(title, style: MyTexts.regular12.copyWith(color: MyColors.gray54)),
              ),
            ],
          ),
          const Gap(4),
          Text(subtitle, style: MyTexts.bold14.copyWith(color: MyColors.black)),
          if (bottomText != null)
            Text(bottomText, style: MyTexts.regular12.copyWith(color: MyColors.primary)),
        ],
      ),
    );
  }

  Widget _buildInStockCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MyColors.grayEA),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("In stock", style: MyTexts.regular12.copyWith(color: MyColors.gray54)),
          const Gap(8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: (controller.item.stock ?? 0) > 0 ? Colors.green.shade50 : Colors.red.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              (controller.item.stock ?? 0) > 0 ? '${controller.item.stock}' : '0',
              style: MyTexts.bold14.copyWith(
                color: (controller.item.stock ?? 0) > 0
                    ? Colors.green.shade700
                    : Colors.red.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String icon, String label, String? value) {
    if (value == null || value.trim().isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SvgPicture.asset(
            icon,
            height: 18,
            width: 18,
            colorFilter: const ColorFilter.mode(MyColors.gray54, BlendMode.srcIn),
          ),
          const Gap(12),
          Text(label, style: MyTexts.medium13.copyWith(color: MyColors.gray54)),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              margin: const EdgeInsets.only(left: 12),
              decoration: BoxDecoration(
                color: MyColors.grayF7,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                value,
                style: MyTexts.medium13.copyWith(color: MyColors.black),
                textAlign: TextAlign.right,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openImageDialog(String imageUrl) {
    if (imageUrl.isEmpty) return;
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            InteractiveViewer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.contain,
                  placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) =>
                      const Icon(Icons.error, color: Colors.white),
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Get.back(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
