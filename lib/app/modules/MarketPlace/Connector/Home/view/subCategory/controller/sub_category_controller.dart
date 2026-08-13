import 'dart:developer';

import 'package:construction_technect/app/core/utils/imports.dart' hide Category;
import 'package:construction_technect/app/core/widgets/error_sheet.dart';
import 'package:construction_technect/app/core/widgets/location_screen.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/controller/connector_home_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/hierarchy_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/marketplace_products_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/services/connector_home_service.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Connection/components/connection_dialogs.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/services/HomeService.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_storage/get_storage.dart';

class SubCategoryController extends GetxController {
  final ConnectorHomeService connectorHomeService = ConnectorHomeService();
  final ConnectorHomeController homeController = Get.find<ConnectorHomeController>();

  /// 🔥 COMMON LOADING
  final RxBool isLoadingSubCategories = false.obs;
  final formKey1 = GlobalKey<FormState>();

  /// 🔥 SUB CATEGORY
  final RxList<SubCategory> subCategoryList = <SubCategory>[].obs;
  final RxInt selectedSubCategoryIndex = 0.obs;
  final RxString selectedCategoryName = ''.obs;

  /// 🔥 PRODUCT CATEGORY (Left Menu)
  final RxList<Product> productList = <Product>[].obs;
  final RxInt selectedProductIndex = 0.obs;
  final RxBool isLoadingProductCategories = false.obs;

  /// 🔥 MARKETPLACE PRODUCTS (Right Grid)
  final RxList<MarketplaceProduct> marketplaceProducts = <MarketplaceProduct>[].obs;
  final RxBool isLoadingProducts = false.obs;
  final RxInt currentPage = 1.obs;
  final RxInt totalPages = 1.obs;
  final RxBool hasMoreData = true.obs;
  final RxString searchQuery = ''.obs;
  final RxBool inStockOnly = false.obs;
  final RxString minPrice = ''.obs;
  final RxString maxPrice = ''.obs;

  // New Filters
  final RxString selectedBrand = ''.obs;
  final RxString selectedUom = ''.obs;
  final RxString selectedPackageType = ''.obs;
  final RxString selectedShape = ''.obs;
  final RxString selectedTexture = ''.obs;
  final RxString selectedColour = ''.obs;
  final RxString selectedSize = ''.obs;
  final RxString sortBy = ''.obs;
  RxString latitude = '0.0'.obs;
  RxString longitude = '0.0'.obs;
  final RxString radiusInKm = '5'.obs;
  final RxString dynamicFilters = ''.obs;

  final RxBool isGridView = false.obs;

  // Pagination Scroll Controllers
  final ScrollController gridScrollController = ScrollController();
  final ScrollController listScrollController = ScrollController();

  // Connection tracking
  final RxMap<String, String> connectionStatuses = <String, String>{}.obs;
  final RxBool isConnecting = false.obs;
  // Wishlist
  final RxSet<String> wishlistIds = <String>{}.obs;
  final RxBool isTogglingWishlist = false.obs;
  late GetStorage _storage;
  // RxList<Address> userAddresses = <Address>[].obs;
  RxBool isLoading = false.obs;
  final RxList<DynamicFilter> filters = <DynamicFilter>[].obs;
  Map<String, TextEditingController> dynamicControllers = {};
  final HomeService _homeService = Get.find<HomeService>();
  RxMap<String, String> appliedSpecFilters = <String, String>{}.obs;

  void applySpecFilters() {
    appliedSpecFilters.clear();
    // ✅ dynamicControllers se values lo
    dynamicControllers.forEach((key, ctrl) {
      if (ctrl.text.isNotEmpty) {
        appliedSpecFilters[key] = ctrl.text;
      }
    });
    log("Applied Spec Filters: $appliedSpecFilters");
    // fetchInventoryList(); // ✅ API call karo filters ke saath
    loadProducts(
      categoryId: productList[selectedProductIndex.value].id,
      index: selectedProductIndex.value,
    );
  }

  void removeFilter(String key) {
    // clear text field
    dynamicControllers[key]?.clear();

    // remove from applied filters
    appliedSpecFilters.remove(key);

    // 🔥 call API again
    loadProducts(
      categoryId: productList[selectedProductIndex.value].id,
      index: selectedProductIndex.value,
    );
  }

  void loadProductsWithRadius() {
    final categoryId = productList[selectedProductIndex.value].id;
    log("Radius filter applied: ${radiusInKm.value}km. Filtering locally...");
    loadProducts(categoryId: categoryId, index: selectedProductIndex.value);
  }

  void clearSpecFilters() {
    appliedSpecFilters.clear();
    dynamicControllers.forEach((key, ctrl) {
      ctrl.clear();
    });
    loadProducts(
      categoryId: productList[selectedProductIndex.value].id,
      index: selectedProductIndex.value,
    );

    // fetchInventoryList(); // ✅ fresh data lo
  }

  @override
  void onInit() {
    super.onInit();
    _storage = GetStorage();
    gridScrollController.addListener(_onGridScroll);
    listScrollController.addListener(_onListScroll);
  }

  RxBool locationSelected = false.obs;

  void openLocationBottomSheet() {
    final locationController = Get.find<LocationController>();
    locationController.openLocationBottomSheet();
  }

  Future<void> fetchProducts() async {
    await loadProducts(categoryId: productList.first.id, index: 0);
  }

  Future<void> fetchFiltersForProductCategory(String categoryProductId) async {
    try {
      isLoading.value = true;

      filters.clear();
      dynamicControllers.clear();

      final res = await _homeService.getDynamicFilters(categoryProductId: categoryProductId);

      if (res.success != true || res.data == null || res.data!.isEmpty) {
        log("❌ No dynamic filters found via API");
        return;
      }

      final dynamicFiltersList = res.data!;

      if (dynamicFiltersList.isEmpty) {
        log("❌ No filters found");
        return;
      }

      // =========================
      // 🔥 ASSIGN FILTERS
      // =========================
      filters.assignAll(dynamicFiltersList.map((e) => DynamicFilter.fromJson(e.toJson())).toList());

      // =========================
      // 🔥 CREATE CONTROLLERS
      // =========================
      for (final filter in filters) {
        final key = filter.filterName ?? "";

        if (key.isNotEmpty) {
          dynamicControllers[key] = TextEditingController();
        }
      }

      filters.refresh(); // Ensure UI sees the updated state

      log("✅ Filters loaded: ${filters.length}");
    } catch (e) {
      log("❌ Error fetching filters: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void selectLocation() {
    locationSelected.value = true;
    Get.back(); // close bottomsheet
  }

  @override
  void onClose() {
    gridScrollController.dispose();
    listScrollController.dispose();
    appliedSpecFilters.clear();
    super.onClose();
  }

  void _onGridScroll() {
    if (gridScrollController.position.pixels >=
        gridScrollController.position.maxScrollExtent - 200) {
      _loadMoreProducts();
    }
  }

  void _onListScroll() {
    if (listScrollController.position.pixels >=
        listScrollController.position.maxScrollExtent - 200) {
      _loadMoreProducts();
    }
  }

  void _loadMoreProducts() {
    if (!isLoadingProducts.value && hasMoreData.value) {
      final currentProdIndex = selectedProductIndex.value;
      if (productList.isNotEmpty && currentProdIndex < productList.length) {
        loadProducts(
          categoryId: productList[currentProdIndex].id,
          index: currentProdIndex,
          loadMore: true,
        );
      }
    }
  }

  // ===============================
  // ✅ LOAD SUB CATEGORY
  // ===============================
  Future<void> loadSubCategory({
    required String categoryId,
    required int index,
    required String categoryName,
  }) async {
    selectedSubCategoryIndex.value = 0;
    selectedCategoryName.value = categoryName;

    isLoadingSubCategories.value = true;
    subCategoryList.clear();
    productList.clear();

    try {
      // =========================
      // 1. FIND CATEGORY FROM categoryMap
      // =========================
      Category? selectedCategory;

      for (final entry in homeController.categoryMap.entries) {
        try {
          selectedCategory = entry.value.firstWhere((cat) => cat.id == categoryId);
          break;
        } catch (_) {}
      }

      // =========================
      // 2. GET SUBCATEGORIES
      // =========================
      final subCategories = selectedCategory?.subCategories ?? [];

      if (subCategories.isEmpty) {
        log("❌ No subcategories found");
        return;
      }

      subCategoryList.assignAll(subCategories);

      log("✅ SubCategories loaded from Catalog (${subCategories.length})");

      // =========================
      // 3. AUTO LOAD PRODUCTS
      // =========================
      if (subCategoryList.isNotEmpty) {
        await loadProductCategory(subCategoryId: subCategoryList.first.id ?? "", index: 0);
      }
    } catch (e) {
      log("❌ Error: $e");
      subCategoryList.clear();
    } finally {
      isLoadingSubCategories.value = false;
    }
  }

  // ===============================
  // ✅ LOAD PRODUCT CATEGORY (Left Menu)
  // ===============================
  Future<void> loadProductCategory({required String subCategoryId, required int index}) async {
    selectedSubCategoryIndex.value = index;

    isLoadingProductCategories.value = true;
    productList.clear();
    marketplaceProducts.clear();

    try {
      // =========================
      // 🔥 GET SUBCATEGORY
      // =========================
      final subCategory = getSubCategoryById(subCategoryId);

      log("👉 Searching ID: $subCategoryId");
      log("👉 Available IDs: ${subCategoryList.map((e) => e.id).toList()}");
      if (subCategory == null) {
        log("❌ SubCategory not found");
        return;
      }

      final List<Product> products = subCategory.products ?? [];

      if (products.isEmpty) {
        log("❌ No products found");
        return;
      }

      // =========================
      // 🔥 DIRECT ASSIGN (NO MAPPING)
      // =========================
      productList.assignAll(products);

      log("✅ Products loaded: ${productList.length}");

      // =========================
      // 🔥 NEXT STEP
      // =========================

      await fetchFiltersForProductCategory(productList.first.id ?? "");

      await loadProducts(categoryId: productList.first.id ?? "", index: 0);
    } catch (e) {
      log("❌ Error: $e");
    } finally {
      isLoadingProductCategories.value = false;
    }
  }

  SubCategory? getSubCategoryById(String subCategoryId) {
    try {
      return subCategoryList.firstWhere((item) => item.id == subCategoryId);
    } catch (e) {
      return null;
    }
  }

  // ===============================
  // ✅ LOAD PRODUCTS (DYNAMIC API)
  // ===============================
  Future<void> loadProducts({
    required String? categoryId,
    required int index,
    bool loadMore = false,
  }) async {
    if (categoryId == null || categoryId.isEmpty) return;

    final hc = Get.find<ConnectorHomeController>();
    String inventoryType = '';
    if (hc.connectorModuleData.isNotEmpty) {
      final mIndex = hc.marketPlace.value;
      if (mIndex >= 0 && mIndex < hc.connectorModuleData.length) {
        inventoryType = hc.connectorModuleData[mIndex].name?.toLowerCase() ?? '';
      }
    }

    // ================= FILTER CHECK =================
    final isFilterApplied =
        searchQuery.value.isNotEmpty ||
        inStockOnly.value ||
        minPrice.value.isNotEmpty ||
        maxPrice.value.isNotEmpty ||
        appliedSpecFilters.isNotEmpty ||
        radiusInKm.value.isNotEmpty;

    // ================= CACHE/LOCAL FILTERING =================
    final cacheKey = "${categoryId}_$inventoryType";

    // 🔥 Skip cache and force API if specific filters are applied
    final forceAPI =
        appliedSpecFilters.isNotEmpty || minPrice.value.isNotEmpty || maxPrice.value.isNotEmpty;

    if (!loadMore && isFilterApplied && !forceAPI) {
      final cachedProducts = myPref.fetchProductCache(cacheKey);
      if (cachedProducts != null && cachedProducts.isNotEmpty) {
        log("📦 Filtering from LOCAL data (Cache)");

        Iterable<MarketplaceProduct> filtered = cachedProducts;

        if (searchQuery.value.isNotEmpty) {
          filtered = filtered.where(
            (p) => p.name.toLowerCase().contains(searchQuery.value.toLowerCase()),
          );
        }

        if (inStockOnly.value) {
          filtered = filtered.where((p) => p.stock > 0);
        }

        // 🔥 Added Local Radius Filtering
        if (radiusInKm.value.isNotEmpty) {
          final double radius = double.tryParse(radiusInKm.value) ?? 0;
          final double userLat = double.tryParse(latitude.value) ?? 0;
          final double userLng = double.tryParse(longitude.value) ?? 0;

          log("Checking radius filter: $radius km from ($userLat, $userLng)");

          if (radius > 0 && userLat != 0 && userLng != 0) {
            filtered = filtered.where((p) {
              if (p.address?.latitude == null || p.address?.longitude == null) {
                return false; // Skip if no product location
              }
              final double pLat = double.tryParse(p.address!.latitude!) ?? 0;
              final double pLng = double.tryParse(p.address!.longitude!) ?? 0;
              if (pLat == 0 || pLng == 0) return false;

              final double distance = Geolocator.distanceBetween(userLat, userLng, pLat, pLng) / 1000;
              return distance <= radius;
            });
          }
        }

        marketplaceProducts.assignAll(filtered.toList());
        hasMoreData.value = false;

        // If we found results locally, return and skip API
        if (marketplaceProducts.isNotEmpty) {
          return;
        } else {
          log("⚠️ Local filtering yielded no results, falling back to API or showing empty.");
          // We can optionally return here to avoid API, but if the local list is empty
          // and we want to be sure, we might want to let it fall through.
          // However, the user said "not get a data from api".
          return;
        }
      }
    }

    // 🔥 If NOT loading more AND NOT filtering, it means it's a NEW CATEGORY selection
    // The user wants FRESH data from API in this case (Skip Cache).
    // if (!loadMore && !isFilterApplied) {
    //   // Continue to API call below
    //   log("🌐 New category selection: Fetching FRESH data from API");
    // }

    // ================= API CALL =================
    if (loadMore && !hasMoreData.value) return;

    if (!loadMore) {
      currentPage.value = 1;
      hasMoreData.value = true;
      marketplaceProducts.clear();
      selectedProductIndex.value = index;
    } else {
      currentPage.value++;
    }

    if (!loadMore) {
      fetchFiltersForProductCategory(categoryId);
    }

    isLoadingProducts.value = true;

    try {
      final response = await connectorHomeService.getProducts(
        categoryProductId: categoryId,
        inventoryType: inventoryType,
        page: currentPage.value,
        search: searchQuery.value.isEmpty ? null : searchQuery.value,
        inStockOnly: inStockOnly.value ? true : null,
        minPrice: minPrice.value.isEmpty ? null : minPrice.value,
        maxPrice: maxPrice.value.isEmpty ? null : maxPrice.value,
        radiusInKm: radiusInKm.value.isEmpty ? null : radiusInKm.value,
        appliedSpecFilters: appliedSpecFilters,
        sortBy: sortBy.value.trim().isEmpty ? null : sortBy.value.trim(),
        latitude: latitude.value.trim().isEmpty ? null : latitude.value.trim(),
        longitude: longitude.value.trim().isEmpty ? null : longitude.value.trim(),
      );

      final products = response.data;

      if (loadMore) {
        marketplaceProducts.addAll(products);
      } else {
        marketplaceProducts.assignAll(products);
      }

      // ✅ Always save to cache (use dynamic key)
      myPref.saveProductCache(cacheKey, products);
      log("💾 Products saved to CACHE for $cacheKey");

      totalPages.value = response.totalPages;
      if (currentPage.value >= totalPages.value) hasMoreData.value = false;
    } catch (e) {
      log("❌ Error fetching products: $e");
    } finally {
      isLoadingProducts.value = false;
    }
  }

  void _checkLocalConnectionStatuses() {
    for (final product in marketplaceProducts) {
      // Seed from API response first
      if (product.connectionStatus.isNotEmpty && product.connectionStatus != 'NOT_REQUESTED') {
        connectionStatuses[product.id] = _mapConnectionStatus(product.connectionStatus);
      }
      // Seed wishlist from API
      if (product.isInWishlist) {
        wishlistIds.add(product.id);
      }
      // Local storage override (in case the state was cached locally)
      final String? localStatus = _storage.read('connection_status_${product.id}');
      if (localStatus != null) {
        connectionStatuses[product.id] = localStatus;
      }
    }
  }

  /// Convert the API connectionStatus enum to a UI-friendly string
  String _mapConnectionStatus(String apiStatus) {
    switch (apiStatus.toUpperCase()) {
      case 'CONNECTED':
        return 'Connected';
      case 'PENDING':
      case 'REQUESTED':
        return 'Requested';
      case 'NOT_REQUESTED':
      default:
        return 'Connect';
    }
  }

  void _saveConnectionStatus(String inventoryId, String status) {
    connectionStatuses[inventoryId] = status;
    _storage.write('connection_status_$inventoryId', status);
  }

  void showConnectConfirmationDialog(String merchantId, String inventoryId, String businessName) {
    // String currentStatus = connectionStatuses[inventoryId] ?? 'Connect';
    // currentStatus = currentStatus.toLowerCase();

    // if (currentStatus == 'requested' ||
    //     currentStatus == 'pending' ||
    //     currentStatus == 'connected' ||
    //     currentStatus == 'approve' ||
    //     currentStatus == 'approved') {
    //   String msg = "Connection already $currentStatus";
    //   if (currentStatus == 'requested' || currentStatus == 'pending') {
    //     msg = "Your connection request is already pending.";
    //   } else if (currentStatus == 'connected' ||
    //       currentStatus == 'approve' ||
    //       currentStatus == 'approved') {
    //     msg = "You are already connected/approved with this merchant.";
    //   }

    //   Get.dialog(
    //     AlertDialog(
    //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    //       title: const Text("Connection Status"),
    //       content: Text(msg),
    //       actions: [
    //         ElevatedButton(
    //           onPressed: () => Get.back(),
    //           style: ElevatedButton.styleFrom(
    //             backgroundColor: MyColors.primary,
    //             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    //           ),
    //           child: const Text("OK", style: TextStyle(color: Colors.white)),
    //         ),
    //       ],
    //     ),
    //   );
    //   return;
    // }

    ConnectionDialogs.showConnectDialog(
      context: Get.context!,
      businessName: businessName,
      onConfirm: () => _requestConnection(merchantId, inventoryId),
    );
  }

  Future<void> _requestConnection(String merchantId, String inventoryId) async {
    isConnecting.value = true;
    try {
      final response = await connectorHomeService.requestConnection(merchantId);

      if (response['success'] == true) {
        _saveConnectionStatus(inventoryId, 'Requested');
        Get.snackbar(
          "Success",
          "Connection request sent successfully",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade50,
        );
      } else {
        final msg = response['message'] ?? "Failed to request connection";
        if (msg.toString().toLowerCase().contains("already pending") ||
            msg.toString().toLowerCase().contains("requested")) {
          _saveConnectionStatus(inventoryId, 'Requested');
          _showAlreadyPendingDialog();
        } else {
          showErrorSheet(msg);
        }
      }
    } catch (e) {
      final errorMsg = e.toString().toLowerCase();
      if (errorMsg.contains("already pending") || errorMsg.contains("already requested")) {
        _saveConnectionStatus(inventoryId, 'Requested');
        _showAlreadyPendingDialog();
      } else {
        showErrorSheet("Failed to send connection request. Please try again.");
      }
    } finally {
      isConnecting.value = false;
    }
  }

  void _showAlreadyPendingDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Connection Status"),
        content: const Text("Your connection is all ready pending"),
        actions: [
          ElevatedButton(
            onPressed: () => Get.back(),
            style: ElevatedButton.styleFrom(
              backgroundColor: MyColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text("OK", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  /// Toggle wishlist for a product — optimistic update then confirm from API
  Future<void> toggleWishlist(String inventoryId) async {
    final wasInWishlist = wishlistIds.contains(inventoryId);

    // Resolve moduleType from current product list
    final product = marketplaceProducts.firstWhereOrNull((p) => p.id == inventoryId);
    String moduleType = product?.inventoryType.toLowerCase() ?? 'material';

    if (moduleType.contains("material")) {
      moduleType = 'material';
    } else if (moduleType.contains("construction")) {
      moduleType = 'construction';
    } else if (moduleType.contains("service")) {
      moduleType = 'service';
    } else if (moduleType.contains("design")) {
      moduleType = 'design';
    } else if (moduleType.contains("fleet")) {
      moduleType = 'fleet';
    } else if (moduleType.contains("tool")) {
      moduleType = 'tools';
    } else if (moduleType.contains("equipment")) {
      moduleType = 'equipment';
    } else if (moduleType.contains("ppe")) {
      moduleType = 'ppe';
    } else if (moduleType.contains("project")) {
      moduleType = 'project';
    }

    // Optimistic toggle
    if (wasInWishlist) {
      wishlistIds.remove(inventoryId);
    } else {
      wishlistIds.add(inventoryId);
    }

    try {
      dynamic response;
      if (wasInWishlist) {
        response = await connectorHomeService.removeFromWishlist(inventoryId, moduleType);
      } else {
        response = await connectorHomeService.addToWishlist(inventoryId, moduleType);
      }

      if (response['success'] != true) {
        // Revert on failure
        if (wasInWishlist) {
          wishlistIds.add(inventoryId);
        } else {
          wishlistIds.remove(inventoryId);
        }
        showErrorSheet(response['message'] ?? 'Failed to update wishlist');
      }
    } catch (e) {
      // Revert on error
      if (wasInWishlist) {
        wishlistIds.add(inventoryId);
      } else {
        wishlistIds.remove(inventoryId);
      }
      showErrorSheet('Failed to update wishlist. Please try again.');
    }
  }

  void onChangeSearch(String query) {
    searchQuery.value = query;
    if (productList.isNotEmpty) {
      final currentProdIndex = selectedProductIndex.value;
      if (currentProdIndex < productList.length) {
        loadProducts(categoryId: productList[currentProdIndex].id, index: currentProdIndex);
      }
    }
  }

  void onToggleInStock(bool value) {
    inStockOnly.value = value;
    _reloadCurrentProducts();
  }

  void applyFilters({
    String? minP,
    String? maxP,
    String? brand,
    String? uom,
    String? packageType,
    String? shape,
    String? texture,
    String? colour,
    String? size,
    String? sort,
    String? lat,
    String? lng,
    String? radius,
    String? filtersStr,
  }) {
    if (minP != null) minPrice.value = minP;
    if (maxP != null) maxPrice.value = maxP;
    if (brand != null) selectedBrand.value = brand;
    if (uom != null) selectedUom.value = uom;
    if (packageType != null) selectedPackageType.value = packageType;
    if (shape != null) selectedShape.value = shape;
    if (texture != null) selectedTexture.value = texture;
    if (colour != null) selectedColour.value = colour;
    if (size != null) selectedSize.value = size;
    if (sort != null) sortBy.value = sort;
    if (lat != null) latitude.value = lat;
    if (lng != null) longitude.value = lng;
    if (radius != null) radiusInKm.value = radius;
    if (filtersStr != null) dynamicFilters.value = filtersStr;

    _reloadCurrentProducts();
  }

  void clearFilters() {
    searchQuery.value = '';
    inStockOnly.value = false;
    minPrice.value = '';
    maxPrice.value = '';
    selectedBrand.value = '';
    selectedUom.value = '';
    selectedPackageType.value = '';
    selectedShape.value = '';
    selectedTexture.value = '';
    selectedColour.value = '';
    selectedSize.value = '';
    sortBy.value = '';
    latitude.value = '';
    longitude.value = '';
    radiusInKm.value = '';
    dynamicFilters.value = '';

    _reloadCurrentProducts();
  }

  void _reloadCurrentProducts() {
    if (productList.isNotEmpty) {
      final currentProdIndex = selectedProductIndex.value;
      if (currentProdIndex < productList.length) {
        loadProducts(categoryId: productList[currentProdIndex].id, index: currentProdIndex);
      }
    }
  }
}
