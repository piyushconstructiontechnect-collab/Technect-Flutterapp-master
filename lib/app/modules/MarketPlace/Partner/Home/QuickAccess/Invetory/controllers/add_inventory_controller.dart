import 'dart:developer';

import 'package:construction_technect/app/core/utils/globals.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/hierarchy_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/AddDeliveryAddress/models/delivery_address_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/QuickAccess/Invetory/model/inventory_item_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/QuickAccess/Invetory/model/marketplace_category_models.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/QuickAccess/Invetory/services/InventoryService.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/services/HomeService.dart' as hs;
import 'package:image_picker/image_picker.dart';

class AddInventoryController extends GetxController {
  final InventoryService _inventoryService = InventoryService();

  final isLoading = false.obs;

  // Form Keys for Step Validation
  final formKey1 = GlobalKey<FormState>();
  final formKey2 = GlobalKey<FormState>();
  final formKey3 = GlobalKey<FormState>();
  final formKey4 = GlobalKey<FormState>();

  // ─────────────────────────────────────────────────────
  // 5-Tier Category Hierarchy
  // ─────────────────────────────────────────────────────
  final modules = <MarketplaceModule>[].obs;
  final mainCategories = <MarketplaceMainCategory>[].obs;
  final categories = <MarketplaceCategory>[].obs;
  final subCategories = <MarketplaceSubCategory>[].obs;
  final categoryProducts = <MarketplaceCategoryProduct>[].obs;

  final catalogHierarchy = Rxn<CatalogResponse>();

  final selectedModuleId = Rxn<String>();
  final selectedModuleName = Rxn<String>();
  final selectedMainCategoryId = Rxn<String>();
  final selectedCategoryId = Rxn<String>();
  final selectedSubCategoryId = Rxn<String>();
  final selectedCategoryProductId = Rxn<String>();

  // Addresses
  final addresses = <DeliveryAddressData>[].obs;
  final selectedAddressId = Rxn<String>();

  // Valid inventoryType values accepted by the API
  static const List<String> inventoryTypeOptions = [
    'material',
    'service',
    'construction',
    'design',
    'fleet',
    'tools',
    'equipment',
    'ppe',
    'other',
  ];
  final selectedInventoryType = 'material'.obs;

  // ─────────────────────────────────────────────────────
  // Common Fields
  // ─────────────────────────────────────────────────────
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final gstPercentageController = TextEditingController();
  final gstAmountController = TextEditingController();
  final finalPriceController = TextEditingController();
  final noteController = TextEditingController();
  final descriptionController = TextEditingController();
  final termsController = TextEditingController();

  // Product Specific Fields
  final brandController = TextEditingController();
  final stockController = TextEditingController();
  final uomController = TextEditingController(); // Unit of Measurement
  final uocController = TextEditingController(); // Unit of Count
  final packageTypeController = TextEditingController();
  final shapeController = TextEditingController();
  final textureController = TextEditingController();
  final colourController = TextEditingController();
  final sizeController = TextEditingController();
  final warehouseDetailsController = TextEditingController();

  // Optional physical properties
  final finenessModulesController = TextEditingController();
  final specificGravityController = TextEditingController();
  final bulkDensityController = TextEditingController();
  final waterAbsorptionController = TextEditingController();
  final moistureContentController = TextEditingController();
  final clayDustContentController = TextEditingController(); // Added missing
  final siltContentController = TextEditingController(); // Added missing
  final machineTypeController = TextEditingController();

  // Generic Service Fields
  final unitController = TextEditingController();
  final referenceUrlController = TextEditingController();
  final featuresController =
      TextEditingController(); // JSON string e.g. [{"key":"val"}]
  final referenceFilesController = TextEditingController();

  // Observables
  final isAvailable = true.obs;

  // ─────────────────────────────────────────────────────
  // Edit Mode
  // ─────────────────────────────────────────────────────
  final isEditMode = false.obs;
  InventoryItem? editingItem;

  // ─────────────────────────────────────────────────────
  // Media
  // ─────────────────────────────────────────────────────
  final RxList<String> pickedFilePathList = <String>[].obs;
  final ImagePicker _picker = ImagePicker();

  // ─────────────────────────────────────────────────────
  // Navigation & Step State
  // ─────────────────────────────────────────────────────
  final pageController = PageController();
  final currentStep = 0.obs;

  @override
  void onInit() {
    super.onInit();
    // Check if we're launched in edit mode
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null && args.containsKey('item')) {
      editingItem = args['item'] as InventoryItem;
      isEditMode.value = true;
      _populateFromItem(editingItem!);
    }
    
    // ✅ Use unified hierarchy instead level-by-level fetching
    fetchFullHierarchy();
    fetchAddresses();
    
    // Auto-calculate finalPrice when price or gstAmount changes
    priceController.addListener(_recalcFinalPrice);
    gstPercentageController.addListener(_recalcGstAndFinalPrice);
  }

  Future<void> fetchFullHierarchy() async {
    try {
      // 1. Try Loading from Storage
      final cached = storage.getCatalogHierarchy();
      if (cached != null) {
        log("📦 Loaded hierarchy from Hive for inventory");
        catalogHierarchy.value = cached;
        _populateModules(cached);
        return;
      }

      // 2. Refresh from API if needed
      final homeService = Get.find<hs.HomeService>();
      final fresh = await homeService.getCategoryHierarchy();
      if (fresh.success == true) {
        catalogHierarchy.value = fresh;
        await storage.setCatalogHierarchy(fresh);
        _populateModules(fresh);
        log("🌐 Hierarchy refreshed from API for inventory");
      }
    } catch (e) {
      log("❌ Hierarchy fetch failed: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void _populateModules(CatalogResponse hierarchy) {
     if (hierarchy.data == null) return;
     modules.clear();
     for (final m in hierarchy.data!) {
        modules.add(MarketplaceModule(
          id: m.id ?? "",
          name: m.name ?? "",
          isActive: m.isActive ?? true,
        ));
     }
  }

  /// Pre-fills all form controllers from an existing InventoryItem.
  void _populateFromItem(InventoryItem item) {
    nameController.text = item.name ?? '';
    brandController.text = item.brand ?? '';
    descriptionController.text = item.description ?? '';
    priceController.text = item.price?.toString() ?? '';
    gstPercentageController.text = item.gstPercentage?.toString() ?? '';
    gstAmountController.text = item.gstAmount?.toString() ?? '';
    finalPriceController.text = item.finalPrice?.toString() ?? '';
    stockController.text = item.stock?.toString() ?? '';
    isAvailable.value = item.isAvailable ?? true;
    selectedInventoryType.value = item.inventoryType ?? 'material';
    selectedCategoryProductId.value = item.categoryProductId;
    selectedAddressId.value = item.addressId;
    if (item.productDetails != null) {
      final d = item.productDetails!;
      uomController.text = d.uom ?? '';
      uocController.text = d.uoc ?? '';
      packageTypeController.text = d.packageType ?? '';
      shapeController.text = d.shape ?? '';
      textureController.text = d.texture ?? '';
      colourController.text = d.colour ?? '';
      sizeController.text = d.size ?? '';
      warehouseDetailsController.text = d.warehouseDetails ?? '';
      noteController.text = d.note ?? '';
      termsController.text = d.termsAndConditions ?? '';
      finenessModulesController.text = d.finenessModules ?? '';
      specificGravityController.text = d.specificGravity?.toString() ?? '';
      bulkDensityController.text = d.bulkDensity?.toString() ?? '';
      waterAbsorptionController.text = d.waterAbsorption?.toString() ?? '';
      moistureContentController.text = d.moistureContent?.toString() ?? '';
      clayDustContentController.text = d.clayDustContent?.toString() ?? '';
      siltContentController.text = d.siltContent?.toString() ?? '';
      machineTypeController.text = d.machineType ?? '';
    }
  }

  // ─────────────────────────────────────────────────────
  // Step Navigation Methods
  // ─────────────────────────────────────────────────────

  void goNext() {
    FocusManager.instance.primaryFocus?.unfocus();

    // Validate current step before proceeding
    bool isValid = false;
    final step = currentStep.value;
    if (step == 0) {
      isValid = formKey1.currentState?.validate() ?? false;
    } else if (step == 1) {
      isValid = formKey2.currentState?.validate() ?? false;
    } else if (step == 2) {
      isValid = formKey3.currentState?.validate() ?? false;
    } else if (step == 3) {
      isValid = formKey4.currentState?.validate() ?? false;
    } else {
      isValid = true;
    }

    if (!isValid) return;

    pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void goBack() {
    FocusManager.instance.primaryFocus?.unfocus();
    pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void clearProductData() {
    isEditMode.value = false;
    editingItem = null;
    currentStep.value = 0;
    pageController.jumpToPage(0);

    selectedInventoryType.value = 'material';
    selectedCategoryProductId.value = null;
    selectedAddressId.value = null;

    nameController.clear();
    brandController.clear();
    descriptionController.clear();
    priceController.clear();
    gstPercentageController.clear();
    gstAmountController.clear();
    finalPriceController.clear();
    stockController.clear();
    isAvailable.value = true;
    warehouseDetailsController.clear();
    noteController.clear();
    termsController.clear();
    uomController.clear();
    uocController.clear();
    packageTypeController.clear();
    shapeController.clear();
    textureController.clear();
    colourController.clear();
    sizeController.clear();
    finenessModulesController.clear();
    specificGravityController.clear();
    bulkDensityController.clear();
    waterAbsorptionController.clear();
    moistureContentController.clear();
    clayDustContentController.clear();
    siltContentController.clear();
    machineTypeController.clear();
    unitController.clear();
    referenceUrlController.clear();
    featuresController.clear();
    referenceFilesController.clear();

    pickedFilePathList.clear();
  }

  void _recalcGstAndFinalPrice() {
    final price = double.tryParse(priceController.text) ?? 0;
    final gstPct = double.tryParse(gstPercentageController.text) ?? 0;
    final gstAmt = (price * gstPct) / 100;
    gstAmountController.text = gstAmt == 0 ? '' : gstAmt.toStringAsFixed(2);
    _recalcFinalPrice();
  }

  void _recalcFinalPrice() {
    final price = double.tryParse(priceController.text) ?? 0;
    final gstAmt = double.tryParse(gstAmountController.text) ?? 0;
    final final_ = price + gstAmt;
    finalPriceController.text = final_ == 0 ? '' : final_.toStringAsFixed(2);
  }

  // ─────────────────────────────────────────────────────
  // Fetching Methods
  // ─────────────────────────────────────────────────────

  Future<void> fetchAddresses({bool forceRefresh = false}) async {
    try {
      final common = Get.find<CommonController>();
      
      // ✅ Sync from the global source of truth (which is already reactive)
      if (common.addresses.isEmpty || forceRefresh) {
        await common.fetchAddresses();
      }

      addresses.assignAll(common.addresses);
      log("📦 Syncing ${addresses.length} addresses from global state");

      // Set default selection if none exists
      if (addresses.isNotEmpty && selectedAddressId.value == null) {
        selectedAddressId.value = addresses.first.id;
      }
    } catch (e) {
      log("❌ Error fetching addresses in AddInventory: $e");
    }
  }

  Future<void> onModuleSelected(String? moduleId, [String? moduleName]) async {
    selectedModuleId.value = moduleId;
    selectedModuleName.value = moduleName;
    selectedMainCategoryId.value = null;
    selectedCategoryId.value = null;
    selectedSubCategoryId.value = null;
    selectedCategoryProductId.value = null;
    mainCategories.clear();
    categories.clear();
    subCategories.clear();
    categoryProducts.clear();

    if (moduleId == null || catalogHierarchy.value == null) return;
    
    final m = catalogHierarchy.value!.data?.firstWhereOrNull((mod) => mod.id == moduleId);
    if (m != null && m.subModules != null) {
      for (final sm in m.subModules!) {
        mainCategories.add(MarketplaceMainCategory(
          id: sm.id ?? "",
          name: sm.name ?? "",
          moduleId: moduleId,
          isActive: sm.isActive ?? true,
        ));
      }
    }
  }

  Future<void> onMainCategorySelected(String? mainCategoryId) async {
    selectedMainCategoryId.value = mainCategoryId;
    selectedCategoryId.value = null;
    selectedSubCategoryId.value = null;
    selectedCategoryProductId.value = null;
    categories.clear();
    subCategories.clear();
    categoryProducts.clear();

    if (mainCategoryId == null || catalogHierarchy.value == null) return;
    
    final m = catalogHierarchy.value!.data?.firstWhereOrNull((mod) => mod.id == selectedModuleId.value);
    final sm = m?.subModules?.firstWhereOrNull((s) => s.id == mainCategoryId);
    
    if (sm != null && sm.categories != null) {
      for (final c in sm.categories!) {
        categories.add(MarketplaceCategory(
          id: c.id ?? "",
          name: c.name ?? "",
          mainCategoryId: mainCategoryId,
          isActive: c.isActive ?? true,
        ));
      }
    }
  }

  Future<void> onCategorySelected(String? categoryId) async {
    selectedCategoryId.value = categoryId;
    selectedSubCategoryId.value = null;
    selectedCategoryProductId.value = null;
    subCategories.clear();
    categoryProducts.clear();

    if (categoryId == null || catalogHierarchy.value == null) return;
    
    final m = catalogHierarchy.value!.data?.firstWhereOrNull((mod) => mod.id == selectedModuleId.value);
    final sm = m?.subModules?.firstWhereOrNull((s) => s.id == selectedMainCategoryId.value);
    final c = sm?.categories?.firstWhereOrNull((cat) => cat.id == categoryId);

    if (c != null && c.subCategories != null) {
      for (final sc in c.subCategories!) {
        subCategories.add(MarketplaceSubCategory(
          id: sc.id ?? "",
          name: sc.name ?? "",
          categoryId: categoryId,
          isActive: sc.isActive ?? true,
        ));
      }
    }
  }

  Future<void> onSubCategorySelected(String? subCategoryId) async {
    selectedSubCategoryId.value = subCategoryId;
    selectedCategoryProductId.value = null;
    categoryProducts.clear();

    if (subCategoryId == null || catalogHierarchy.value == null) return;
    
    final m = catalogHierarchy.value!.data?.firstWhereOrNull((mod) => mod.id == selectedModuleId.value);
    final sm = m?.subModules?.firstWhereOrNull((s) => s.id == selectedMainCategoryId.value);
    final c = sm?.categories?.firstWhereOrNull((cat) => cat.id == selectedCategoryId.value);
    final sc = c?.subCategories?.firstWhereOrNull((sub) => sub.id == subCategoryId);

    if (sc != null && sc.products != null) {
      for (final p in sc.products!) {
        categoryProducts.add(MarketplaceCategoryProduct(
          id: p.id ?? "",
          name: p.name ?? "",
          subCategoryId: subCategoryId,
          isActive: p.isActive ?? true,
        ));
      }
    }
  }

  // ─────────────────────────────────────────────────────
  // Media Logic
  // ─────────────────────────────────────────────────────

  Future<void> pickImages() async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      pickedFilePathList.addAll(images.map((e) => e.path));
    }
  }

  void removeImage(int index) {
    pickedFilePathList.removeAt(index);
  }

  // ─────────────────────────────────────────────────────
  // Create Product (Material)
  // API: POST /v1/api/business/inventory/products
  // ─────────────────────────────────────────────────────

  Future<void> createProduct() async {
    if (selectedCategoryProductId.value == null ||
        selectedAddressId.value == null ||
        nameController.text.isEmpty ||
        priceController.text.isEmpty ||
        stockController.text.isEmpty) {
      SnackBars.errorSnackBar(content: "Please fill all required (*) fields");
      return;
    }

    isLoading.value = true;
    final type = selectedInventoryType.value;

    // Route non-material types to the generic API
    if (type != 'material') {
      final Map<String, dynamic> genericFields = {
        "inventoryType": type.toLowerCase(),
        "categoryProductId": selectedCategoryProductId.value,
        "addressId": selectedAddressId.value,
        "name": nameController.text,
        if (brandController.text.isNotEmpty) "brand": brandController.text,
        if (descriptionController.text.isNotEmpty) "description": descriptionController.text,
        "price": priceController.text,
        "gstPercentage": gstPercentageController.text,
        "gstAmount": gstAmountController.text,
        "finalPrice": finalPriceController.text,
        "stock": stockController.text,
        "isAvailable": isAvailable.value ? "true" : "false",
        "unit": uomController.text.isNotEmpty ? uomController.text : "item",
        if (noteController.text.isNotEmpty) "note": noteController.text,
      };

      try {
        final response = await _inventoryService.createInventoryGeneric(
          fields: genericFields,
          filePaths: pickedFilePathList,
        );
        if (response['success'] == true) {
          Get.back();
          SnackBars.successSnackBar(content: "Inventory item added");
        } else {
          SnackBars.errorSnackBar(content: response['message'] ?? "Failed to add item");
        }
      } catch (e) {
        SnackBars.errorSnackBar(content: "Error: $e");
      } finally {
        isLoading.value = false;
      }
      return;
    }

    // Otherwise, continue with the material product creation logic
    final Map<String, dynamic> fields = {
      "inventoryType": selectedInventoryType.value.toLowerCase(),
      "categoryProductId": selectedCategoryProductId.value,
      "addressId": selectedAddressId.value,
      "name": nameController.text,
      "brand": brandController.text,
      "description": descriptionController.text,
      "price": priceController.text,
      "gstPercentage": gstPercentageController.text,
      "gstAmount": gstAmountController.text,
      "finalPrice": finalPriceController.text,
      "stock": stockController.text,
      "warehouseDetails": warehouseDetailsController.text,
      "note": noteController.text,
      "termsAndConditions": termsController.text,
      "uom": uomController.text,
      "uoc": uocController.text,
      "packageType": packageTypeController.text,
      "shape": shapeController.text,
      "texture": textureController.text,
      "colour": colourController.text,
      "size": sizeController.text,
      if (finenessModulesController.text.isNotEmpty)
        "finenessModules": finenessModulesController.text,
      if (specificGravityController.text.isNotEmpty)
        "specificGravity": double.tryParse(specificGravityController.text) ?? 0,
      if (bulkDensityController.text.isNotEmpty)
        "bulkDensity": double.tryParse(bulkDensityController.text) ?? 0,
      if (waterAbsorptionController.text.isNotEmpty)
        "waterAbsorption": double.tryParse(waterAbsorptionController.text) ?? 0,
      if (moistureContentController.text.isNotEmpty)
        "moistureContent": double.tryParse(moistureContentController.text) ?? 0,
      if (clayDustContentController.text.isNotEmpty)
        "clayDustContent": double.tryParse(clayDustContentController.text) ?? 0,
      if (siltContentController.text.isNotEmpty)
        "siltContent": double.tryParse(siltContentController.text) ?? 0,
      if (machineTypeController.text.isNotEmpty) "machineType": machineTypeController.text,
    };

    try {
      final response = await _inventoryService.createInventoryProduct(
        fields: fields,
        filePaths: pickedFilePathList,
      );
      if (response['success'] == true) {
        Get.back();
        SnackBars.successSnackBar(content: "Product added to inventory");
      } else {
        SnackBars.errorSnackBar(content: response['message'] ?? "Failed to add product");
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: "Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // ─────────────────────────────────────────────────────
  // Update Product (PATCH)
  // ─────────────────────────────────────────────────────

  Future<void> updateProduct() async {
    if (editingItem?.id == null) {
      SnackBars.errorSnackBar(content: "Cannot update: item ID missing");
      return;
    }

    isLoading.value = true;
    final Map<String, dynamic> fields = {
      "inventoryType": selectedInventoryType.value.toLowerCase(),
      if (selectedCategoryProductId.value != null)
        "categoryProductId": selectedCategoryProductId.value,
      if (selectedAddressId.value != null) "addressId": selectedAddressId.value,
      "name": nameController.text,
      "brand": brandController.text,
      "description": descriptionController.text,
      "price": priceController.text,
      "gstPercentage": gstPercentageController.text,
      "gstAmount": gstAmountController.text,
      "finalPrice": finalPriceController.text,
      "stock": stockController.text,
      "isAvailable": isAvailable.value ? "true" : "false",
      "warehouseDetails": warehouseDetailsController.text,
      "note": noteController.text,
      "termsAndConditions": termsController.text,
      "uom": uomController.text,
      "uoc": uocController.text,
      "packageType": packageTypeController.text,
      "shape": shapeController.text,
      "texture": textureController.text,
      "colour": colourController.text,
      "size": sizeController.text,
      if (finenessModulesController.text.isNotEmpty)
        "finenessModules": finenessModulesController.text,
      if (specificGravityController.text.isNotEmpty)
        "specificGravity": specificGravityController.text,
      if (bulkDensityController.text.isNotEmpty) "bulkDensity": bulkDensityController.text,
      if (waterAbsorptionController.text.isNotEmpty)
        "waterAbsorption": waterAbsorptionController.text,
      if (moistureContentController.text.isNotEmpty)
        "moistureContent": moistureContentController.text,
      if (clayDustContentController.text.isNotEmpty)
        "clayDustContent": clayDustContentController.text,
      if (siltContentController.text.isNotEmpty) "siltContent": siltContentController.text,
      if (machineTypeController.text.isNotEmpty) "machineType": machineTypeController.text,
    };

    try {
      final response = await _inventoryService.updateInventoryProduct(
        id: editingItem!.id!,
        fields: fields,
        filePaths: pickedFilePathList.toList(),
      );
      if (response['success'] == true) {
        Get.back(result: true); // signal caller to refresh
        SnackBars.successSnackBar(content: "Product updated successfully");
      } else {
        SnackBars.errorSnackBar(content: response['message'] ?? "Failed to update product");
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: "Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // ─────────────────────────────────────────────────────
  // Create Service (Generic)
  // ─────────────────────────────────────────────────────

  Future<void> createService() async {
    if (selectedCategoryProductId.value == null ||
        selectedAddressId.value == null ||
        nameController.text.isEmpty ||
        priceController.text.isEmpty) {
      SnackBars.errorSnackBar(content: "Please fill all required fields");
      return;
    }

    isLoading.value = true;
    final Map<String, dynamic> fields = {
      "inventoryType": selectedInventoryType.value,
      "categoryProductId": selectedCategoryProductId.value,
      "addressId": selectedAddressId.value,
      "name": nameController.text,
      if (brandController.text.isNotEmpty) "brand": brandController.text,
      if (descriptionController.text.isNotEmpty) "description": descriptionController.text,
      "price": priceController.text,
      "gstPercentage": gstPercentageController.text,
      "gstAmount": gstAmountController.text,
      "finalPrice": finalPriceController.text,
      "stock": stockController.text,
      "isAvailable": isAvailable.value ? "true" : "false",
      "unit": unitController.text,
      "uom": unitController.text,
      if (noteController.text.isNotEmpty) "note": noteController.text,
      if (referenceUrlController.text.isNotEmpty) "referenceUrl": referenceUrlController.text,
      if (featuresController.text.isNotEmpty) "features": featuresController.text,
    };

    try {
      final response = await _inventoryService.createInventoryGeneric(
        fields: fields,
        filePaths: pickedFilePathList,
      );
      if (response['success'] == true) {
        Get.back();
        SnackBars.successSnackBar(content: "Service added to inventory");
      } else {
        SnackBars.errorSnackBar(content: response['message'] ?? "Failed to add service");
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: "Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // ─────────────────────────────────────────────────────
  // Dispose
  // ─────────────────────────────────────────────────────

  @override
  void onClose() {
    nameController.dispose();
    priceController.dispose();
    gstPercentageController.dispose();
    gstAmountController.dispose();
    finalPriceController.dispose();
    noteController.dispose();
    descriptionController.dispose();
    termsController.dispose();
    brandController.dispose();
    stockController.dispose();
    uomController.dispose();
    uocController.dispose();
    packageTypeController.dispose();
    shapeController.dispose();
    textureController.dispose();
    colourController.dispose();
    sizeController.dispose();
    warehouseDetailsController.dispose();
    finenessModulesController.dispose();
    specificGravityController.dispose();
    bulkDensityController.dispose();
    waterAbsorptionController.dispose();
    moistureContentController.dispose();
    clayDustContentController.dispose();
    siltContentController.dispose();
    machineTypeController.dispose();
    unitController.dispose();
    referenceUrlController.dispose();
    featuresController.dispose();
    referenceFilesController.dispose();
    super.onClose();
  }
}
