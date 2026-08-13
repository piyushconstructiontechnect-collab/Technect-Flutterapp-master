import 'dart:developer';

import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/services/connector_home_service.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/view/subCategory/controller/sub_category_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/AddressModel.dart';
import 'package:construction_technect/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LocationBottomSheet extends StatelessWidget {
  const LocationBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LocationController>();

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Obx(() {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 24),

            /// Title
            const Text(
              "Select location",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1B2F62),
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Choose where you want your items delivered",
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),

            const SizedBox(height: 24),

            /// Tabs
            Container(
              height: 52,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  tabButton(controller, "Saved Addresses", 0),
                  tabButton(controller, "Add New", 1),
                ],
              ),
            ),

            const SizedBox(height: 24),

            /// TAB CONTENT - Wrapped in Flexible to fix overflow
            Expanded(
              child: controller.isLoading.value
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: CircularProgressIndicator(color: Color(0xFF1B2F62)),
                      ),
                    )
                  : controller.selectedTab.value == 0
                      ? savedAddressList(controller)
                      : SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: addNewAddressView(),
                        ),
            ),

            const SizedBox(height: 24),

            /// Continue Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B2F62),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () => controller.confirmAddress(context),
                child: const Text(
                  "Confirm Selection",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        );
      }),
    );
  }

  /// Tab Button
  Widget tabButton(LocationController controller, String text, int index) {
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.changeTab(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: controller.selectedTab.value == index ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: controller.selectedTab.value == index
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Text(
            text,
            style: TextStyle(
              fontWeight: controller.selectedTab.value == index ? FontWeight.w600 : FontWeight.w500,
              color: controller.selectedTab.value == index
                  ? const Color(0xFF1B2F62)
                  : Colors.grey.shade500,
            ),
          ),
        ),
      ),
    );
  }

  /// SAVED ADDRESS LIST
  Widget savedAddressList(LocationController controller) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: controller.userAddresses.length,
      itemBuilder: (context, index) {
        final address = controller.userAddresses[index];
        return addressTile(controller, address);
      },
    );
  }

  /// ADDRESS TILE
  Widget addressTile(LocationController controller, Address address) {
    return Obx(() {
      final isSelected = controller.selectedAddress.value?.id == address.id;

      return GestureDetector(
        onTap: () {
          controller.selectAddress(address);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFF5F7FA) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? const Color(0xFF1B2F62) : Colors.grey.shade200,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF1B2F62) : Colors.grey.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.location_on_rounded,
                  color: isSelected ? Colors.white : Colors.grey.shade500,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (address.addressType ?? address.addressLine1 ?? "Address").capitalizeFirst!,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: isSelected ? const Color(0xFF1B2F62) : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${address.addressLine1 ?? ''}, ${address.addressLine2 ?? ''}, ${address.city ?? ''}, ${address.state ?? ''}, ${address.pinCode ?? ''}",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(Icons.check_circle_rounded, color: Color(0xFF1B2F62), size: 24)
              else
                Icon(Icons.circle_outlined, color: Colors.grey.shade300, size: 24),
            ],
          ),
        ),
      );
    });
  }

  /// ADD NEW ADDRESS TAB
  Widget addNewAddressView() {
    return GestureDetector(
      onTap: () {
        Get.find<LocationController>().openAddAddress();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200, width: 1.5),
          color: Colors.white,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(color: Color(0xFF1B2F62), shape: BoxShape.circle),
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Add New Address",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1B2F62),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Set a new location",
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400, size: 28),
          ],
        ),
      ),
    );
  }
}

class LocationController extends GetxController {
  final ConnectorHomeService connectorHomeService = ConnectorHomeService();

  RxList<Address> userAddresses = <Address>[].obs;
  Rx<Address?> selectedAddress = Rx<Address?>(null);
  RxBool isLoading = false.obs;
  final selectedTab = 0.obs;

  void changeTab(int index) {
    selectedTab.value = index;
  }

  Future<void> openAddAddress() async {
    // Navigate to the Delivery Location screen as linked in the drawer
    await Get.toNamed(Routes.DELIVERY_LOCATION);

    // After returning, refresh addresses
    selectedTab.value = 0; // Switch back to Saved Addresses tab
    await fetchAddresses(selectNewest: true);
    openLocationBottomSheet();
  }

  Future<void> fetchAddresses({bool showLoading = true, bool selectNewest = false}) async {
    if (showLoading) isLoading.value = true;

    try {
      final response = await connectorHomeService.getAddress();
      final addresses = response.data?.addresses ?? [];

      userAddresses.assignAll(addresses);

      if (selectNewest && addresses.isNotEmpty) {
        selectedAddress.value = addresses.first; // Assuming newest is first
      }

      /// OPEN BOTTOMSHEET AFTER FETCH
      if (userAddresses.isNotEmpty) {
        openLocationBottomSheet();
      }
    } catch (e) {
      log("Error fetching addresses: $e");
    } finally {
      if (showLoading) isLoading.value = false;
    }
  }

  void openLocationBottomSheet() {
    if (Get.isBottomSheetOpen ?? false) return;

    Get.bottomSheet(
      const LocationBottomSheet(),
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
    );
  }

  void selectAddress(Address address) {
    selectedAddress.value = address;
  }

  void confirmAddress(BuildContext context) {
    if (selectedAddress.value != null) {
      final subCategoryController = Get.find<SubCategoryController>();
      subCategoryController.latitude.value = selectedAddress.value?.latitude ?? "";
      subCategoryController.longitude.value = selectedAddress.value?.longitude ?? "";

      if (Get.isBottomSheetOpen ?? false) {
        Navigator.pop(context); // Use GetX's native method for its own bottomSheet
      }

      subCategoryController.fetchProducts();
    } else {
      Get.snackbar(
        "Selection Required",
        "Please select a location to continue",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade100,
        colorText: Colors.orange.shade900,
      );
    }
  }
}
