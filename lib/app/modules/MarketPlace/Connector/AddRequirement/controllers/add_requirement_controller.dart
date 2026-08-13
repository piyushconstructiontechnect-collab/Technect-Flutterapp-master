import 'dart:developer';

import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/AddRequirement/services/AddRequirementService.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/hierarchy_model.dart' as hierarchy;
import 'package:construction_technect/app/modules/MarketPlace/Connector/Requirement/controllers/requirement_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/ProfileModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Product/AddProduct/models/get_filter_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Product/AddProduct/service/AddProductService.dart';
import 'package:intl/intl.dart';

class AddRequirementController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final scrollController = ScrollController();
  final isLoading = false.obs;

  // Form Controllers
  final quantityController = TextEditingController();
  final noteController = TextEditingController();
  final radiusController = TextEditingController();

  // Filters
  RxList<FilterData> filters = <FilterData>[].obs;
  FilterData? uomFilter;
  RxList<String> uomOptions = <String>[].obs;
  Rxn<String> selectedUOM = Rxn<String>();

  // Category Hierarchy Data
  Rxn<hierarchy.CatalogResponse> categoryHierarchy = Rxn<hierarchy.CatalogResponse>();
  RxList<hierarchy.Module> mainCategories = <hierarchy.Module>[].obs;
  RxList<hierarchy.SubModule> subCategories = <hierarchy.SubModule>[].obs;
  RxList<hierarchy.Category> productCategories = <hierarchy.Category>[].obs;
  RxList<hierarchy.SubCategory> subProductCategories = <hierarchy.SubCategory>[].obs;

  // Reactive name lists for dropdowns
  RxList<String> mainCategoryNames = <String>[].obs;
  RxList<String> subCategoryNames = <String>[].obs;
  RxList<String> productCategoryNames = <String>[].obs;
  RxList<String> subProductCategoryNames = <String>[].obs;

  // Category Selections
  Rxn<String> selectedMainCategory = Rxn<String>();
  Rxn<String> selectedSubCategory = Rxn<String>();
  Rxn<String> selectedProductCategory = Rxn<String>();
  Rxn<String> selectedSubProductCategory = Rxn<String>();
  Rxn<String> selectedMainCategoryId = Rxn<String>();
  Rxn<String> selectedSubCategoryId = Rxn<String>();
  Rxn<String> selectedProductCategoryId = Rxn<String>();
  Rxn<String> selectedSubProductCategoryId = Rxn<String>();

  // Site Address
  RxList<SiteLocation> siteLocations = <SiteLocation>[].obs;
  RxInt selectedSiteAddressId = 0.obs;
  RxString selectedSiteAddressName = ''.obs;
  Rxn<SiteLocation> selectedSiteAddress = Rxn<SiteLocation>();

  // Estimate Delivery Date
  Rxn<DateTime> estimateDeliveryDate = Rxn<DateTime>();
  final estimateDeliveryDateController = TextEditingController();

  final requirementService = AddRequirementService();
  final AddProductService filterService = AddProductService();

  int? requirementId; // For edit mode

  @override
  void onInit() {
    super.onInit();
    _initializeCategoryHierarchy();
    _fetchSiteAddresses().then((_) {
      _populateFromArguments(Get.arguments);
    });
  }

  void _initializeCategoryHierarchy() {
    final cachedHierarchy = myPref.fetchHierarchyModel();
    if (cachedHierarchy != null) {
      categoryHierarchy.value = cachedHierarchy;
      _populateCategoriesFromHierarchy(cachedHierarchy);
    }
  }

  void _populateCategoriesFromHierarchy(hierarchy.CatalogResponse hierarchy) {
    mainCategories.value = hierarchy.data ?? [];
    mainCategoryNames.value = mainCategories
        .map((e) => e.name ?? '')
        .where((name) => name.isNotEmpty)
        .toList();
  }

  // Main Category Selection
  void onMainCategorySelected(String? categoryName) {
    if (categoryName == null) {
      _clearSubCategories();
      return;
    }

    selectedMainCategory.value = categoryName;
    final selected = mainCategories.firstWhereOrNull(
      (c) => c.name == categoryName,
    );
    selectedMainCategoryId.value = selected?.id;

    if (selected != null && selected.subModules != null) {
      subCategories.value = selected.subModules!;
      subCategoryNames.value = subCategories
          .map((e) => e.name ?? '')
          .where((name) => name.isNotEmpty)
          .toList();
    } else {
      _clearSubCategories();
    }
  }

  // Sub Category Selection
  void onSubCategorySelected(String? subCategoryName) {
    if (subCategoryName == null) {
      _clearProductCategories();
      return;
    }

    selectedSubCategory.value = subCategoryName;
    final selectedSub = subCategories.firstWhereOrNull(
      (s) => s.name == subCategoryName,
    );
    selectedSubCategoryId.value = selectedSub?.id;

    if (selectedSub != null && selectedSub.categories != null) {
      productCategories.value = selectedSub.categories!;
      productCategoryNames.value = productCategories
          .map((e) => e.name ?? '')
          .where((name) => name.isNotEmpty)
          .toList();

      _clearSubProductCategories(); // The structure changed, so reset
    } else {
      _clearProductCategories();
    }
  }

  // Product Category Selection
  Future<void> onProductCategorySelected(String? productCategoryName) async {
    if (productCategoryName == null) {
      _clearSubProductCategories();
      _clearFilters();
      return;
    }

    selectedProductCategory.value = productCategoryName;
    final selectedProduct = productCategories.firstWhereOrNull(
      (p) => p.name == productCategoryName,
    );
    selectedProductCategoryId.value = selectedProduct?.id;

    // Fetch filters for the selected product category
    if (selectedProductCategoryId.value != null) {
      // Assuming fetchFilters still works with IDs or we pass it as it is
      // Convert to int if filterService still expects int
      final idInt = int.tryParse(selectedProductCategoryId.value!) ?? 0;
      await fetchFilters(idInt);
    }

    if (selectedProduct != null && selectedProduct.subCategories != null) {
      subProductCategories.value = selectedProduct.subCategories!;
      subProductCategoryNames.value = subProductCategories
          .map((e) => e.name ?? '')
          .where((name) => name.isNotEmpty)
          .toList();
    } else {
      _clearSubProductCategories();
    }
  }

  // Fetch Filters
  Future<void> fetchFilters(
    int productCategoryId, {
    bool showLoader = true,
  }) async {
    try {
      if (showLoader) {
        isLoading.value = true;
      }
      final result = await filterService.getFilter(productCategoryId);

      if (result.success == true && result.data != null) {
        filters.value = result.data!;

        // Find UOM filter
        uomFilter = filters.firstWhereOrNull(
          (filter) =>
              filter.filterName?.toLowerCase() == 'uom' ||
              filter.filterName?.toLowerCase() == 'unit_of_measure' ||
              filter.filterLabel?.toLowerCase().contains('uom') == true ||
              filter.filterLabel?.toLowerCase().contains('unit') == true,
        );

        if (uomFilter != null && uomFilter!.dropdownList != null) {
          uomOptions.value = uomFilter!.dropdownList!;
        } else {
          uomOptions.clear();
          selectedUOM.value = null;
        }
      } else {
        filters.clear();
        uomFilter = null;
        uomOptions.clear();
        selectedUOM.value = null;
      }
    } catch (e) {
      log('Error fetching filters: $e');
      filters.clear();
      uomFilter = null;
      uomOptions.clear();
      selectedUOM.value = null;
    } finally {
      if (showLoader) {
        isLoading.value = false;
      }
    }
  }

  void _clearFilters() {
    filters.clear();
    uomFilter = null;
    uomOptions.clear();
    selectedUOM.value = null;
  }

  // Sub Product Category Selection
  void onSubProductCategorySelected(String? subProductCategoryName) {
    if (subProductCategoryName == null) {
      selectedSubProductCategory.value = null;
      selectedSubProductCategoryId.value = null;
      return;
    }

    selectedSubProductCategory.value = subProductCategoryName;
    final selected = subProductCategories.firstWhereOrNull(
      (s) => s.name == subProductCategoryName,
    );
    selectedSubProductCategoryId.value = selected?.id;
  }

  void _clearSubCategories() {
    subCategories.clear();
    subCategoryNames.clear();
    selectedSubCategory.value = null;
    selectedSubCategoryId.value = null;
    _clearProductCategories();
    _clearFilters();
  }

  void _clearProductCategories() {
    productCategories.clear();
    productCategoryNames.clear();
    selectedProductCategory.value = null;
    selectedProductCategoryId.value = null;
    _clearSubProductCategories();
    _clearFilters();
  }

  void _clearSubProductCategories() {
    subProductCategories.clear();
    subProductCategoryNames.clear();
    selectedSubProductCategory.value = null;
    selectedSubProductCategoryId.value = null;
  }

  // Site Address
  Future<void> _fetchSiteAddresses() async {
    siteLocations.value =
        Get.find<CommonController>().profileData.value.data?.siteLocations ??
        [];
    _syncSelectedSiteAddress();
  }

  void selectSiteAddress(SiteLocation? site) {
    if (site != null) {
      selectedSiteAddress.value = site;
      selectedSiteAddressId.value = site.id ?? 0;
      selectedSiteAddressName.value = site.siteName ?? '';
    } else {
      selectedSiteAddress.value = null;
      selectedSiteAddressId.value = 0;
      selectedSiteAddressName.value = '';
    }
  }

  // Helper method to sync selectedSiteAddress with ID
  void _syncSelectedSiteAddress() {
    if (selectedSiteAddressId.value > 0) {
      final site = siteLocations.firstWhereOrNull(
        (s) => s.id == selectedSiteAddressId.value,
      );
      selectedSiteAddress.value = site;
      if (site != null) {
        selectedSiteAddressName.value = site.siteName ?? '';
      }
    } else {
      selectedSiteAddress.value = null;
      selectedSiteAddressName.value = '';
    }
  }

  // Date Selection
  Future<void> selectEstimateDeliveryDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: estimateDeliveryDate.value ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      estimateDeliveryDate.value = picked;
      estimateDeliveryDateController.text = formattedEstimateDeliveryDate;
    }
  }

  String get formattedEstimateDeliveryDate {
    if (estimateDeliveryDate.value == null) return '';
    return DateFormat('yyyy-MM-dd').format(estimateDeliveryDate.value!);
  }

  Future<void> _populateFromArguments(dynamic args) async {
    if (args == null) return;

    if (args is Map) {
      requirementId = args['requirementId'];
      log('args: $args');
      // Populate quantity
      if (args['quantity'] != null) {
        quantityController.text = args['quantity'].toString();
      }

      // Populate UOM
      if (args['uom'] != null) {
        selectedUOM.value = args['uom'];
      }

      // Populate note
      if (args['note'] != null) {
        noteController.text = args['note'];
      }
      if (args['radius'] != null) {
        radiusController.text = args['radius'].toString();
      }

      // Populate estimate delivery date
      if (args['estimate_delivery_date'] != null) {
        try {
          estimateDeliveryDate.value = DateTime.parse(
            args['estimate_delivery_date'],
          );
          estimateDeliveryDateController.text = formattedEstimateDeliveryDate;
        } catch (e) {
          log('Error parsing date: $e');
        }
      }

      // Populate site address
      if (args['site_address_id'] != null) {
        final siteId = args['site_address_id'] as int;
        selectedSiteAddressId.value = siteId;
        _syncSelectedSiteAddress();
      }

      // Populate categories from IDs
      if (args['main_category_id'] != null) {
        final mainCatId = args['main_category_id'].toString();
        final mainCat = mainCategories.firstWhereOrNull(
          (c) => c.id == mainCatId,
        );
        if (mainCat != null) {
          selectedMainCategoryId.value = mainCatId;
          selectedMainCategory.value = mainCat.name;

          // Populate sub categories
          if (mainCat.subModules != null) {
            subCategories.value = mainCat.subModules!;
            subCategoryNames.value = subCategories
                .map((e) => e.name ?? '')
                .where((name) => name.isNotEmpty)
                .toList();

            // Set sub category if ID provided
            if (args['sub_category_id'] != null) {
              final subCatId = args['sub_category_id'].toString();
              final subCat = subCategories.firstWhereOrNull(
                (s) => s.id == subCatId,
              );
              if (subCat != null) {
                selectedSubCategoryId.value = subCatId;
                selectedSubCategory.value = subCat.name;

                // Populate product categories
                if (subCat.categories != null) {
                  productCategories.value = subCat.categories!;
                  productCategoryNames.value = productCategories
                      .map((e) => e.name ?? '')
                      .where((name) => name.isNotEmpty)
                      .toList();

                  // Set product category if ID provided
                  if (args['category_product_id'] != null) {
                    final productCatId = args['category_product_id'].toString();
                    final productCat = productCategories.firstWhereOrNull(
                      (p) => p.id == productCatId,
                    );
                    if (productCat != null) {
                      selectedProductCategoryId.value = productCatId;
                      selectedProductCategory.value = productCat.name;

                      // Fetch filters for UOM
                      final idInt = int.tryParse(productCatId) ?? 0;
                      await fetchFilters(idInt, showLoader: false);

                      // Populate sub product categories
                      if (productCat.subCategories != null &&
                          productCat.subCategories!.isNotEmpty) {
                        subProductCategories.value =
                            productCat.subCategories!;
                        subProductCategoryNames.value = subProductCategories
                            .map((e) => e.name ?? '')
                            .where((name) => name.isNotEmpty)
                            .toList();

                        // Set sub product category if ID provided
                        if (args['product_sub_category_id'] != null) {
                          final subProductCatId =
                              args['product_sub_category_id'].toString();
                          final subProductCat = subProductCategories
                              .firstWhereOrNull((s) => s.id == subProductCatId);
                          if (subProductCat != null) {
                            selectedSubProductCategoryId.value =
                                subProductCatId;
                            selectedSubProductCategory.value =
                                subProductCat.name;
                          }
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  bool _validateForm() {
    if (selectedMainCategory.value == null) {
      SnackBars.errorSnackBar(content: "Please select main category");
      return false;
    }

    if (selectedSubCategory.value == null) {
      SnackBars.errorSnackBar(content: "Please select sub category");
      return false;
    }

    if (selectedProductCategory.value == null) {
      SnackBars.errorSnackBar(content: "Please select product category");
      return false;
    }

    if (quantityController.text.trim().isEmpty) {
      SnackBars.errorSnackBar(content: "Please enter quantity");
      return false;
    }

    if (selectedSiteAddressName.value.isEmpty) {
      SnackBars.errorSnackBar(content: "Please select site address");
      return false;
    }

    return true;
  }

  Map<String, dynamic> _buildFormData() {
    return {
      "main_category_id": selectedMainCategoryId.value,
      "sub_category_id": selectedSubCategoryId.value,
      "category_product_id": selectedProductCategoryId.value,
      "product_sub_category_id": selectedSubProductCategoryId.value,
      "quantity": int.tryParse(quantityController.text.trim()) ?? 0,
      "uom": selectedUOM.value ?? "",
      "site_address_id": selectedSiteAddressId.value,
      "radius": radiusController.text,
      "estimate_delivery_date": formattedEstimateDeliveryDate.isNotEmpty
          ? formattedEstimateDeliveryDate
          : null,
      "note": noteController.text.trim(),
    };
  }

  Future<void> submitRequirement() async {
    if (!_validateForm()) return;

    isLoading.value = true;
    try {
      final data = _buildFormData();

      if (requirementId != null) {
        await requirementService.updateRequirement(
          requirementId: requirementId!,
          data: data,
        );
        final RequirementController requirementController =
            Get.find<RequirementController>();
        await requirementController.fetchRequirementsList();
        Get.back();
      } else {
        await requirementService.createRequirement(data: data);
        Get.back();
      }
    } catch (e) {
      // ignore: avoid_print
      log(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    quantityController.dispose();
    noteController.dispose();
    estimateDeliveryDateController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}
