import 'package:construction_technect/app/core/utils/common_appbar.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/AddDeliveryAddress/models/delivery_address_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/DeliveryLocation/controller/delivery_location_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/ProfileModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/Profile/components/add_certificate.dart';

class DeliveryLocationView extends GetView<DeliveryLocationController> {
  DeliveryLocationView({super.key});

  final CommonController commonController = Get.find<CommonController>();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: hideKeyboard,
      child: Scaffold(
        body: Stack(
          children: [
            const CommonBgImage(),
            Obx(
              () => controller.isLoading.value
                  ? const Center(child: CircularProgressIndicator())
                  : const SizedBox.shrink(),
            ),
            Column(
              children: [
                CommonAppBar(
                  backgroundColor: Colors.transparent,
                  title: const Text('Select location'),
                  isCenter: false,
                  leading: IconButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(
                      Icons.arrow_back_ios_new_sharp,
                      color: Colors.black,
                      size: 20,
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
                          const Gap(16),
                          // Build Search for also i wat border for it
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: MyColors.gra54.withValues(alpha: 0.8),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: MyColors.grayEA.withValues(
                                    alpha: 0.32,
                                  ),
                                  blurRadius: 4,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: TextField(
                              onChanged: (value) => controller.searchQuery.value = value,
                              decoration: InputDecoration(
                                hintText: "Search addresses...",
                                hintStyle: MyTexts.medium15.copyWith(color: MyColors.grayA5),
                                border: InputBorder.none,
                                icon: const Icon(Icons.search, color: MyColors.gray2E),
                              ),
                            ),
                          ),
                          const Gap(16),
                          // Add Address Button
                          // GestureDetector(
                          //   onTap: controller.useCurrentLocationAsDefault,
                          //   child: Container(
                          //     decoration: BoxDecoration(
                          //       color: Colors.white,
                          //       borderRadius: BorderRadius.circular(16),
                          //       boxShadow: [
                          //         BoxShadow(
                          //           color: MyColors.grayEA.withValues(
                          //             alpha: 0.32,
                          //           ),
                          //           blurRadius: 4,
                          //         ),
                          //       ],
                          //     ),
                          //     padding: const EdgeInsets.all(16),
                          //     child: Row(
                          //       children: [
                          //         const Icon(
                          //           Icons.gps_not_fixed_rounded,
                          //           color: MyColors.gray2E,
                          //         ),
                          //         const Gap(8),
                          //         Text(
                          //           "Use my Current Location",
                          //           style: MyTexts.medium15.copyWith(
                          //             color: MyColors.gray2E,
                          //           ),
                          //         ),
                          //       ],
                          //     ),
                          //   ),
                          // ),
                          GestureDetector(
                            onTap: controller.addAddress,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: MyColors.grayEA.withValues(
                                      alpha: 0.32,
                                    ),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  SvgPicture.asset(Asset.add),
                                  const Gap(8),
                                  Text(
                                    "Add New Address",
                                    style: MyTexts.medium15.copyWith(
                                      color: MyColors.gray2E,
                                    ),
                                  ),
                                  const Spacer(),
                                  const Icon(Icons.arrow_forward_ios),
                                ],
                              ),
                            ),
                          ),
                          const Gap(16),
                          Text(
                            'Saved Addresses',
                            style: MyTexts.bold16.copyWith(
                              color: MyColors.black,
                            ),
                          ),
                          const Gap(16),
                          Obx(() {
                            final addressList = controller.filteredAddresses;

                            if (controller.isLoading.value && addressList.isEmpty) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(24.0),
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }

                            return CommonAddressList(
                              addresses: addressList,
                              onEdit: (id) async {
                                await commonController.editAddress(id);
                                controller.fetchAddresses();
                              },
                              onShare: (address) => controller.shareAddress(address),
                              onDelete: (id) async {
                                await commonController.deleteDeliveryAddress(id);
                                controller.fetchAddresses();
                              },
                              onSetDefault: (id) async {
                                await commonController.setDefaultAddress(id);
                                controller.fetchAddresses();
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
          ],
        ),
      ),
    );
  }
}

class CommonAddressList extends StatelessWidget {
  final List<dynamic>? addresses;
  final Function(String id)? onEdit;
  final Function(String id)? onDelete;
  final Function(String id)? onSetDefault;
  final Function(dynamic address)? onShare;
  final bool? isBack;

  const CommonAddressList({
    super.key,
    required this.addresses,
    this.onEdit,
    this.onDelete,
    this.onSetDefault,
    this.onShare,
    this.isBack = false,
  });

  @override
  Widget build(BuildContext context) {
    if (addresses == null || addresses!.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            children: [
              const Icon(
                Icons.location_off_outlined,
                size: 48,
                color: MyColors.gray54,
              ),
              const Gap(8),
              Text(
                "No saved addresses found",
                style: MyTexts.medium14.copyWith(color: MyColors.gray54),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: addresses!.length,
      itemBuilder: (context, index) {
        final dynamic item = addresses![index];

        // Normalize data based on model type
        String addressId = "";
        String label = "Address";
        String fullAddress = "";
        bool isDefault = false;

        if (item is DeliveryAddressData) {
          addressId = item.id ?? "";
          label = item.label ?? "Address";
          fullAddress = item.fullAddress;
          isDefault = item.isDefault ?? false;
        } else if (item is SiteLocation) {
          addressId = item.id?.toString() ?? "";
          label = item.siteName ?? "Address";
          fullAddress = item.fullAddress ?? "";
          isDefault = item.isDefault ?? false;
        } else if (item is Map) {
          addressId = item['id']?.toString() ?? "";
          label = item['label'] ?? item['siteName'] ?? "Address";
          fullAddress = item['fullAddress'] ?? "";
          isDefault = item['isDefault'] ?? false;
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: MyColors.grayEA.withValues(alpha: 0.32),
                blurRadius: 4,
              ),
            ],
          ),
          child: Container(
            decoration: BoxDecoration(
              color: isDefault == true ? MyColors.veryPaleBlue : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: isDefault == true
                  ? Border.all(color: MyColors.verypaleBlue, width: 1.2)
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: isDefault == true
                      ? (isBack == true ? () => Get.back() : null)
                      : () => onSetDefault?.call(addressId),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: MyColors.primary.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.location_on,
                            color: MyColors.primary,
                            size: 18,
                          ),
                        ),
                        const Gap(12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      label,
                                      style: MyTexts.medium16.copyWith(
                                        color: MyColors.black,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (isDefault == true) ...[
                                    const Gap(8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: MyColors.primary,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        'Default',
                                        style: MyTexts.medium13.copyWith(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const Gap(4),
                              Text(
                                fullAddress,
                                style: MyTexts.medium14.copyWith(
                                  color: MyColors.gray54,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const Gap(8),
                        Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                if (onShare != null) {
                                  onShare!(item);
                                }
                              },
                              iconSize: 20,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: const Icon(
                                Icons.share_outlined,
                                color: MyColors.grey,
                              ),
                            ),
                            const Gap(8),
                            PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  onEdit?.call(addressId);
                                } else if (value == 'delete') {
                                  onDelete?.call(addressId);
                                }
                              },
                              icon: const Icon(
                                Icons.more_horiz,
                                size: 20,
                                color: MyColors.grey,
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Row(
                                    children: [
                                      Icon(Icons.edit_outlined, size: 18),
                                      Gap(8),
                                      Text('Edit'),
                                    ],
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                        size: 18,
                                      ),
                                      Gap(8),
                                      Text(
                                        'Delete',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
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
      },
    );
  }
}
