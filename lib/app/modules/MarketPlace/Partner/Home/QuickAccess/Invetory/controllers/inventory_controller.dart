import 'dart:async';
import 'dart:developer';

import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/QuickAccess/Invetory/model/inventory_item_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/QuickAccess/Invetory/services/InventoryService.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/services/HomeService.dart';

class InventoryController extends GetxController {
  final HomeService _homeService = Get.find<HomeService>();

  final InventoryService _inventoryService = InventoryService();

  RxBool isLoading = false.obs;

  // Inventory List State
  Rx<InventoryListResponse> inventoryList = InventoryListResponse().obs;
  RxList<InventoryItem> filteredItems = <InventoryItem>[].obs;

  RxString searchQuery = ''.obs;
  RxString selectedStatus = "".obs;
  RxBool inStockOnly = true.obs;

  TextEditingController searchController = TextEditingController();
  Timer? _searchDebounce;
  RxList<Map<String, String>> inventoryTabs = <Map<String, String>>[].obs;


  @override
  void onInit() {
    super.onInit();
    fetchInventoryTabs();
  }

  @override
  void onClose() {
    searchController.dispose();
    _searchDebounce?.cancel();
    super.onClose();
  }

  Future<void> fetchInventoryTabs() async {
    try {
      final res = await _homeService.getAllModules(mFor: "connector");
      if (res.success == true && res.data?.modules != null) {
        final modules = res.data!.modules!;
        inventoryTabs.clear();
        for (final module in modules) {
          if (module.name != null && module.id != null) {
            inventoryTabs.add({
              'label': module.name!,
              'value': module.name!.toLowerCase().trim(),
            });
          }
        }
        // ✅ First tab auto select karo
        if (inventoryTabs.isNotEmpty) {
          final firstTab = inventoryTabs.first;
          await setInventoryType(firstTab['value']!);
        }
      }
    } catch (e) {
      log("Error fetching tabs: $e");
    }
  }
  Future<void> removeService(String id) async {
    try {
      isLoading.value = true;

      final success = await _inventoryService.deleteService(id);

      if (success) {
        Get.snackbar("Success", "Service deleted successfully");
        fetchInventoryList(); // refresh list
      } else {
        Get.snackbar("Error", "Failed to delete service");
      }
    } catch (e) {
      Get.snackbar("Error", e.toString());
    } finally {
      isLoading.value = false;
    }
  }
  Future<void> fetchInventoryList({String? search}) async {
    try {
      isLoading.value = true;
      final result = await _inventoryService.fetchInventoryItems(
        inventoryType: selectedStatus.value,
        search: search ?? searchQuery.value,
        inStockOnly: inStockOnly.value,
      );

      if (result.success == true) {
        inventoryList.value = result;
        filteredItems.assignAll(result.data ?? []);
      }
    } catch (e) {
      log('Error fetching unified inventory', error: e);
    } finally {
      isLoading.value = false;
    }
  }

  void onSearchChanged(String? value) {
    searchQuery.value = value ?? '';
    if (_searchDebounce?.isActive ?? false) _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      fetchInventoryList(search: value);
    });
  }

  Future<void> setInventoryType(String type) async {
    if (selectedStatus.value != type) {
      selectedStatus.value = type;
      searchController.clear();
      searchQuery.value = "";
      await fetchInventoryList();
    }
  }

  void toggleInStock(bool value) {
    inStockOnly.value = value;
    fetchInventoryList();
  }
}
