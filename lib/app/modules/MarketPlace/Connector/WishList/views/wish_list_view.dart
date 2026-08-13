import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/view/subCategory/view/product_details.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/WishList/controllers/wish_list_controller.dart';

class WishListView extends GetView<WishListController> {
  const WishListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          "My Wishlist",
          style: TextStyle(fontSize: 18, color: Colors.black, fontWeight: FontWeight.w500),
        ),
        centerTitle: true,
        // actions: [
        //   Padding(
        //     padding: const EdgeInsets.only(right: 16),
        //     child: GestureDetector(
        //       onTap: () {
        //         controller.isGridView.value = !controller.isGridView.value;
        //       },
        //       child: Obx(
        //         () => Container(
        //           padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        //           decoration: BoxDecoration(
        //             color: Colors.white,
        //             borderRadius: BorderRadius.circular(10),
        //             border: Border.all(color: Colors.grey.shade300),
        //           ),
        //           child: Row(
        //             children: [
        //               Icon(
        //                 Icons.grid_view_rounded,
        //                 color: controller.isGridView.value ? MyColors.warning : Colors.grey,
        //                 size: 18,
        //               ),
        //               const SizedBox(width: 4),
        //               Icon(
        //                 Icons.format_list_bulleted_rounded,
        //                 color: !controller.isGridView.value ? MyColors.warning : Colors.grey,
        //                 size: 18,
        //               ),
        //             ],
        //           ),
        //         ),
        //       ),
        //     ),
        //   ),
        // ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.filteredProducts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.favorite_border, size: 60, color: Colors.grey.shade300),
                const SizedBox(height: 16),
                const Text(
                  "Your wishlist is empty",
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            Expanded(
              child:
                  //  controller.isGridView.value
                  //     ? GridView.builder(
                  //         controller: controller.scrollController,
                  //         padding: const EdgeInsets.all(16),
                  //         gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  //           crossAxisCount: 2,
                  //           crossAxisSpacing: 12,
                  //           mainAxisSpacing: 16,
                  //           childAspectRatio: 0.52,
                  //         ),
                  //         itemCount: controller.filteredProducts.length,
                  //         itemBuilder: (context, index) {
                  //           final product = controller.filteredProducts[index];
                  //           final imageUrl = (product.images?.isNotEmpty ?? false)
                  //               ? product.images!.first.url
                  //               : "";
                  //           return Obx(() {
                  //             final status = controller.connectionStatuses[product.id] ?? 'Connect';
                  //             final isInWishlist = controller.wishlistIds.contains(product.id);
                  //             return _buildGridCard(
                  //               companyName: product.name,
                  //               address: product.brand,
                  //               price: product.price,
                  //               unit: product.productDetails?.uom ?? 'unit',
                  //               imageUrl: imageUrl,
                  //               logoUrl: product.merchantProfile?.logo?.url ?? '',
                  //               connectionStatus: status,
                  //               isInWishlist: isInWishlist,
                  //               onTap: () {
                  //                 Get.to(
                  //                   () => const ProductDetailScreen(),
                  //                   arguments: {'inventoryId': product.id},
                  //                 );
                  //               },
                  //               onConnect: () {
                  //                 controller.showConnectConfirmationDialog(
                  //                   product.merchantProfileId,
                  //                   product.id,
                  //                   product.brand,
                  //                 );
                  //               },
                  //               onWishlist: () =>
                  //                   controller.toggleWishlist(product.id, product.inventoryType),
                  //             );
                  //           });
                  //         },
                  //       )
                  //     :
                  ListView.builder(
                    controller: controller.scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: controller.filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = controller.filteredProducts[index];
                      final imageUrl = (product.images?.isNotEmpty ?? false)
                          ? product.images!.first.url
                          : "";
                      return Obx(() {
                        final status = product.approvalStatus ?? 'Connect';
                        final isInWishlist = controller.wishlistIds.contains(product.id);
                        return _buildProductCard(
                          companyName: product.name,
                          address: product.address?.fullAddress ?? product.brand,
                          price: product.price,
                          unit: product.productDetails?.uom ?? 'unit',
                          imageUrl: imageUrl,
                          logoUrl: product.merchantProfile?.logo?.url ?? '',
                          connectionStatus: status,
                          isInWishlist: isInWishlist,
                          onTap: () {
                            Get.to(
                              () => const ProductDetailScreen(),
                              arguments: {'inventoryId': product.id},
                            );
                          },
                          onConnect: () {
                            controller.showConnectConfirmationDialog(
                              product.merchantProfileId,
                              product.id,
                              product.brand,
                            );
                          },
                          onWishlist: () =>
                              controller.toggleWishlist(product.id, product.inventoryType),
                        );
                      });
                    },
                  ),
            ),
            if (controller.isLoadMore.value)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        );
      }),
    );
  }

  Widget _buildGridCard({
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
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: logoUrl,
                      width: 24,
                      height: 24,
                      fit: BoxFit.cover,
                      errorWidget: (context, url, error) => const Icon(Icons.business, size: 16),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          companyName,
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          address,
                          style: TextStyle(fontSize: 9, color: Colors.grey.shade500),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Stack(
              children: [
                ClipRRect(
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    width: double.infinity,
                    height: 100,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(color: Colors.grey.shade100),
                    errorWidget: (context, url, error) => Container(color: Colors.grey.shade100),
                  ),
                ),
                Positioned(
                  right: 4,
                  top: 4,
                  child: GestureDetector(
                    onTap: onWishlist,
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: Colors.white.withOpacity(0.8),
                      child: Icon(
                        isInWishlist ? Icons.favorite : Icons.favorite_border,
                        color: isInWishlist ? Colors.red : Colors.grey,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Ex factory Price",
                    style: TextStyle(fontSize: 9, color: Colors.grey.shade500),
                  ),
                  Text(
                    "₹$price/$unit",
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: onConnect,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: connectionStatus == 'Connect' ? Colors.white : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Center(
                        child: Text(
                          connectionStatus,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: connectionStatus == 'Connect' ? Colors.black : Colors.grey,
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

  Widget _buildProductCard({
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
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  left: 4,
                  top: 4,
                  child: GestureDetector(
                    onTap: onWishlist,
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: Colors.white.withOpacity(0.8),
                      child: Icon(
                        isInWishlist ? Icons.favorite : Icons.favorite_border,
                        color: isInWishlist ? Colors.red : Colors.grey,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: logoUrl,
                            width: 20,
                            height: 20,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            companyName,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      address,
                      style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                      maxLines: 1,
                    ),
                    const SizedBox(height: 8),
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
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: onConnect,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: connectionStatus == 'Connect'
                                  ? Colors.white
                                  : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Text(
                              connectionStatus,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: connectionStatus == 'Connect' ? Colors.black : Colors.grey,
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
}
