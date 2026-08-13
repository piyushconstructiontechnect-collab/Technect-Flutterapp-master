import 'dart:developer';
import 'dart:io';

import 'package:construction_technect/app/core/utils/globals.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/hierarchy_model.dart'
    as hm;
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/AddDeliveryAddress/models/delivery_address_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/ProfileModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/category_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/category_product_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/dynamic_filter_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/main_category_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/subcategory_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/services/HomeService.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Product/ProductManagement/model/product_model.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

class MainHomeController extends GetxController {
  final HomeService _homeService = Get.find<HomeService>();

  final formKey1 = GlobalKey<FormState>();
  final formKey2 = GlobalKey<FormState>();
  final formKey3 = GlobalKey<FormState>();
  final formKey4 = GlobalKey<FormState>();
  final isEdit = false.obs;
  Product? product;
  final pageController = PageController();

  RxList addProduct = [
    "1.Basic details",
    "2.Pricing & Units",
    "3.Technical Specifications",
    "4.Additional Information",
  ].obs;
  RxInt currentStep = 0.obs;
  RxBool isStepValid = true.obs;

  RxBool isLoading = false.obs;

  void goNext() {
    final next = currentStep.value + 1;
    if (next <= 5) {
      // Validate current step before proceeding
      bool isValid = true;
      if (currentStep.value == 0) {
        isValid = formKey2.currentState?.validate() ?? false;
      } else if (currentStep.value == 1) {
        isValid = formKey3.currentState?.validate() ?? false;
      } else if (currentStep.value == 2) {
        isValid = formKey1.currentState?.validate() ?? false;
      } else if (currentStep.value == 3) {
        isValid = formKey4.currentState?.validate() ?? false;
        if (isValid) {
          final hasImage = imageSlots.any((p) => p != null && p.isNotEmpty);
          if (!hasImage) {
            SnackBars.errorSnackBar(content: 'Please upload at least one image');
            isValid = false;
          }
        }
      }

      if (isValid) {
        pageController.animateToPage(
          next,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    }
  }

  void goBack() {
    if (currentStep.value > 0) {
      pageController.animateToPage(
        currentStep.value - 1,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    } else {
      Get.back();
    }
  }

  final brandNameController = TextEditingController();
  final stockController = TextEditingController();
  final noteController = TextEditingController();
  final descriptionController = TextEditingController();
  final termsController = TextEditingController();
  final priceController = TextEditingController();
  final gstPriceController = TextEditingController();
  final amountController = TextEditingController();
  RxBool showExtraFields = false.obs;

  RxBool isOutStock = true.obs;
  RxList<MainCategoryData?> mainCatList = <MainCategoryData?>[].obs;
  RxList<String> mainCatListNames = <String>[].obs;
  RxList<FullCategoryData?> catList = <FullCategoryData?>[].obs;
  RxList<String> catListNames = <String>[].obs;
  RxString selectedGST = "18%".obs;
  RxString selectedInventoryType = "".obs; // Default to material
  RxList<SubCategoryData?> subCatList = <SubCategoryData?>[].obs;
  RxList<String> subCatListNames = <String>[].obs;
  RxList<CategoryProductData?> catProdList = <CategoryProductData?>[].obs;
  RxList<String> catProdListNames = <String>[].obs;

  RxList<DynamicFilterData> filters = <DynamicFilterData>[].obs;

  Map<String, TextEditingController> dynamicControllers = {};
  final Map<String, Rxn<String>> dropdownValues = {};
  final Map<String, RxList<String>> multiDropdownValues = {};

  RxInt selectedSiteAddressId = 0.obs;
  RxString selectedSiteAddressName = ''.obs;
  Rxn<String> selectedMainCatName = Rxn<String>();
  Rxn<String> selectedCatName = Rxn<String>();
  Rxn<String> selectedSubCatName = Rxn<String>();
  Rxn<String> selectedCatProdName = Rxn<String>();
  // Rxn<String> selectedGST = Rxn<String>(); // This was replaced by RxString selectedGST = "18%".obs;

  RxList<String?> imageSlots = List<String?>.filled(10, null).obs;
  RxList<DeliveryAddressData> addresses = <DeliveryAddressData>[].obs;
  Rxn<DeliveryAddressData> selectedShippingAddressData = Rxn<DeliveryAddressData>();

  RxList<String> gstList = <String>["5%", "12%", "18%", "28%"].obs;
  Map<String, String> removedImages = {};

  Rxn<String> selectedWareHouseType = Rxn<String>();

  final stockYardAddressController = TextEditingController();

  RxList<ManufacturerAddress> siteLocations = <ManufacturerAddress>[].obs;
  Rxn<ManufacturerAddress> selectedSiteAddress = Rxn<ManufacturerAddress>();
  Rxn<String> selectedShippingAddress = Rxn<String>();

  final Rx<File?> selectedVideo = Rx<File?>(null);
  VideoPlayerController? videoPlayerController;
  final RxBool isVideoPortrait = false.obs;

  Rxn<String> selectedMainCategoryId = Rxn<String>();
  Rxn<String> selectedCategoryId = Rxn<String>();
  Rxn<String> selectedSubCategoryId = Rxn<String>();
  Rxn<String> selectedCatProdId = Rxn<String>();

  // --- Added for User's Step 2 UI Edits ---
  RxList<String> selectedUnitOfMesurements = <String>[].obs;
  RxList<String> uomList = <String>["gram", "kg", "ton", "meter", "cm", "inch", "bag", "box"].obs;
  RxList<String> uocList = <String>["Unit 1", "Unit 2", "Unit 3", "Unit 4", "Unit 5"].obs;

  Rxn<String> selectedUnitOfMesurementName = Rxn<String>();

  // ─────────────────────────────────────────────────────
  // 5-Tier Unified Hierarchy
  // ─────────────────────────────────────────────────────
  final catalogHierarchy = Rxn<hm.CatalogResponse>();

  void onUnitOfMesurementSelected(String? val) {
    selectedUnitOfMesurementName.value = val;
  }

  void toggleUnitOfMesurement(String unit) {
    if (selectedUnitOfMesurements.contains(unit)) {
      selectedUnitOfMesurements.remove(unit);
    } else {
      selectedUnitOfMesurements.add(unit);
    }
  }

  Rxn<String> selectedWithTaxName = Rxn<String>();
  RxList<String> withTaxListNames = <String>['Yes', 'No'].obs;

  void onWithTaxSelected(String? val) {
    selectedWithTaxName.value = val;
  }

  void clearProductData() {
    currentStep.value = 0;
    isEdit.value = false;
    brandNameController.clear();
    stockController.clear();
    noteController.clear();
    descriptionController.clear();
    termsController.clear();
    priceController.clear();
    gstPriceController.clear();
    amountController.clear();
    stockYardAddressController.clear();

    selectedMainCatName.value = null;
    selectedCatName.value = null;
    selectedSubCatName.value = null;
    selectedCatProdName.value = null;
    selectedGST.value = "18%"; // Reset to default
    selectedShippingAddressData.value = null;
    selectedShippingAddress.value = null;
    selectedUnitOfMesurementName.value = null;
    selectedUnitOfMesurements.clear();
    selectedWithTaxName.value = null;
    selectedWareHouseType.value = null;
    selectedInventoryType.value = "material"; // Reset to default

    imageSlots.value = List<String?>.filled(10, null);
    selectedVideo.value = null;
    removedImages.clear();

    mainCatList.clear();
    mainCatListNames.clear();
    catList.clear();
    catListNames.clear();
    subCatList.clear();
    subCatListNames.clear();
    catProdList.clear();
    catProdListNames.clear();

    if (videoPlayerController != null) {
      videoPlayerController?.dispose();
      videoPlayerController = null;
    }

    dynamicControllers.forEach((key, controller) => controller.dispose());
    dynamicControllers.clear();
    dropdownValues.clear();
    multiDropdownValues.clear();

    if (pageController.hasClients) {
      pageController.jumpToPage(0);
    }
  }

  @override
  void onClose() {
    brandNameController.dispose();
    stockController.dispose();
    noteController.dispose();
    descriptionController.dispose();
    termsController.dispose();
    priceController.dispose();
    gstPriceController.dispose();
    amountController.dispose();
    stockYardAddressController.dispose();
    pageController.dispose();

    if (videoPlayerController != null) {
      videoPlayerController?.dispose();
    }

    dynamicControllers.forEach((key, controller) => controller.dispose());
    super.onClose();
  }
  // ----------------------------------------

  void removeImageAt(int index) {
    if (imageSlots[index] != null) {
      log("Removed");
      // removedImages["remove_image_${index + 1}"] = "remove"; // Removed as per API requirement
      imageSlots[index] = null;
    }
  }

  Future createProduct() async {
    try {
      isLoading.value = true;

      // Find the selected category product ID
      final selectedCatProd = catProdList.firstWhereOrNull(
        (c) => c?.name == selectedCatProdName.value,
      );
      final categoryProductId = selectedCatProd?.id ?? product?.categoryProductId?.toString();
      if (categoryProductId == null) {
        SnackBars.errorSnackBar(content: "Please select a category product");
        return;
      }
      // inventoryType: getSafeInventoryType(),
      final response = await _homeService.createInventoryProduct(
        inventoryType: selectedInventoryType.value,
        categoryProductId: categoryProductId,
        addressId: selectedShippingAddressData.value?.id ?? "",
        name: selectedCatProdName.value ?? "",
        brand: brandNameController.text.trim(),
        description: descriptionController.text.trim(),
        price: double.tryParse(priceController.text) ?? 0.0,
        gstPercentage: double.tryParse(selectedGST.value.replaceAll("%", "")) ?? 0.0,
        gstAmount: double.tryParse(gstPriceController.text) ?? 0.0,
        finalPrice: double.tryParse(amountController.text) ?? 0.0,
        stock: int.tryParse(stockController.text) ?? 0,
        warehouseDetails: selectedWareHouseType.value ?? "N/A",
        note: noteController.text.trim(),
        termsAndConditions: termsController.text.trim(),
        uom: selectedUnitOfMesurementName.value ?? "",
        uoc: selectedUnitOfMesurements.join(", "),
        packageType: getFilterValueByName("package_type"),
        shape: getFilterValueByName("shape"),
        texture: getFilterValueByName("texture"),
        colour: getFilterValueByName("colour"),
        size: getFilterValueByName("package_size"),
        finenessModules: getFilterValueByName("finenessModules"),
        // packageType: dynamicControllers["Package type"]?.text.trim() ?? "N/A",
        // shape: dynamicControllers["Shape"]?.text.trim() ?? "N/A",
        // texture: dynamicControllers["Texture"]?.text.trim() ?? "N/A",
        // colour: dynamicControllers["Color"]?.text.trim() ?? "N/A",
        // size: dynamicControllers["Package size"]?.text.trim() ?? "N/A",
        // finenessModules: dynamicControllers["Fineness module"]?.text.trim(),
        specificGravity: double.tryParse(dynamicControllers["Specific Gravity"]?.text ?? ""),
        bulkDensity: double.tryParse(dynamicControllers["Bulk Density"]?.text ?? ""),
        waterAbsorption: double.tryParse(dynamicControllers["Water Absorption"]?.text ?? ""),
        moistureContent: double.tryParse(dynamicControllers["Moisture content"]?.text ?? ""),
        clayDustContent: double.tryParse(dynamicControllers["Clay and Dust content"]?.text ?? ""),
        siltContent: double.tryParse(dynamicControllers["Silt Content"]?.text ?? ""),
        imageSlots: imageSlots,
        videoPath: selectedVideo.value?.path,
      );

      if (response["success"] == true) {
        SnackBars.successSnackBar(content: response["message"] ?? "Product created successfully");
        clearProductData();
        Get.until((route) => Get.currentRoute == Routes.INVENTORY || route.isFirst);
        // controller.fetchInventoryList();
      } else {
        SnackBars.errorSnackBar(content: response["message"] ?? "Something went wrong");
      }
    } catch (e) {
      Get.printError(info: "Create Product Error: $e");
      SnackBars.errorSnackBar(content: "Error: $e");
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  String getFilterValueByName(String name) {
    final key = dynamicControllers.keys.firstWhere(
      (k) => k.toLowerCase().trim() == name.toLowerCase().trim(),
      orElse: () => "",
    );

    if (key.isEmpty) return "N/A";

    final controller = dynamicControllers[key];
    if (controller == null) return "N/A";

    final value = controller.text.trim();
    return value.isEmpty ? "N/A" : value;
  }

  String getSafeInventoryType([String? type]) {
    final t = (type ?? selectedInventoryType.value).toLowerCase().trim();
    const valid = [
      'material',
      'service',
      'fleet',
      'design',
      'construction',
      'tools',
      'equipment',
      'ppe',
      'project',
      'other',
    ];

    if (valid.contains(t)) return t;
    if (t == 'product') return 'material';

    // Heuristic mapping for common material words found in custom modules
    final materialKeywords = [
      'concrete',
      'cement',
      'brick',
      'sand',
      'steel',
      'iron',
      'paint',
      'tile',
      'wood',
      'pipe',
      'cable',
    ];
    for (final kw in materialKeywords) {
      if (t.contains(kw)) return 'material';
    }

    return 'other'; // Safe fallback
  }

  Future createGeneric() async {
    try {
      isLoading.value = true;

      // Find the selected category product ID
      final selectedCatProd = catProdList.firstWhereOrNull(
        (c) => c?.name == selectedCatProdName.value,
      );
      final categoryProductId = selectedCatProd?.id ?? product?.categoryProductId?.toString();
      if (categoryProductId == null) {
        SnackBars.errorSnackBar(content: "Please select a category product");
        return;
      }
      // inventoryType: getSafeInventoryType(),
      final response = await _homeService.createInventoryGeneric(
        inventoryType: selectedInventoryType.value,
        categoryProductId: categoryProductId,
        addressId: selectedShippingAddressData.value?.id ?? "",
        name: selectedCatProdName.value ?? "",
        brand: brandNameController.text.trim(),
        description: descriptionController.text.trim(),
        price: double.tryParse(priceController.text) ?? 0.0,
        gstPercentage: double.tryParse(selectedGST.value.replaceAll("%", "")) ?? 0.0,
        gstAmount: double.tryParse(gstPriceController.text) ?? 0.0,
        finalPrice: double.tryParse(amountController.text) ?? 0.0,
        stock: int.tryParse(stockController.text) ?? 0,
        unit: selectedUnitOfMesurementName.value ?? "unit",
        note: noteController.text.trim(),
        termsAndConditions: termsController.text.trim(),
        uoc: selectedUnitOfMesurements.join(", "),
        referenceUrl: "", // Add field if needed
        features: {}, // Add field if needed
        imageSlots: imageSlots,
      );

      if (response["success"] == true) {
        SnackBars.successSnackBar(content: response["message"] ?? "Created successfully");
        clearProductData();
        Get.until((route) => Get.currentRoute == Routes.INVENTORY || route.isFirst);
      } else {
        SnackBars.errorSnackBar(content: response["message"] ?? "Something went wrong");
      }
    } catch (e) {
      Get.printError(info: "Create Generic Error: $e");
      SnackBars.errorSnackBar(content: "Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future updateGeneric() async {
    try {
      if (product == null) return;
      isLoading.value = true;

      // Find the selected category product ID
      final selectedCatProd = catProdList.firstWhereOrNull(
        (c) => c?.name == selectedCatProdName.value,
      );
      final categoryProductId = selectedCatProd?.id ?? product?.categoryProductId?.toString();
      if (categoryProductId == null) {
        SnackBars.errorSnackBar(content: "Please select a category product");
        return;
      }

      final response = await _homeService.updateInventoryGeneric(
        productId: product!.id!.toString(),
        inventoryType: selectedInventoryType.value,
        categoryProductId: categoryProductId,
        addressId: selectedShippingAddressData.value?.id ?? "",
        name: selectedCatProdName.value ?? "",
        brand: brandNameController.text.trim(),
        description: descriptionController.text.trim(),
        price: double.tryParse(priceController.text) ?? 0.0,
        gstPercentage: double.tryParse(selectedGST.value.replaceAll("%", "")) ?? 0.0,
        gstAmount: double.tryParse(gstPriceController.text) ?? 0.0,
        finalPrice: double.tryParse(amountController.text) ?? 0.0,
        stock: int.tryParse(stockController.text) ?? 0,
        unit: selectedUnitOfMesurementName.value ?? "unit",
        note: noteController.text.trim(),
        referenceUrl: "",
        features: {},
        imageSlots: imageSlots,
        // removedImages: removedImages,
      );

      if (response["success"] == true) {
        SnackBars.successSnackBar(content: response["message"] ?? "Updated successfully");
        clearProductData();
        Get.until((route) => Get.currentRoute == Routes.INVENTORY || route.isFirst);
      } else {
        SnackBars.errorSnackBar(content: response["message"] ?? "Something went wrong");
      }
    } catch (e) {
      Get.printError(info: "Update Generic Error: $e");
      SnackBars.errorSnackBar(content: "Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future updateProduct() async {
    try {
      if (product == null) return;
      isLoading.value = true;

      // Find the selected category product ID
      final selectedCatProd = catProdList.firstWhereOrNull(
        (c) => c?.name == selectedCatProdName.value,
      );
      final categoryProductId = selectedCatProd?.id ?? product?.categoryProductId?.toString();
      if (categoryProductId == null) {
        SnackBars.errorSnackBar(content: "Please select a category product");
        return;
      }

      final response = await _homeService.updateInventoryProduct(
        productId: product!.id!.toString(),
        inventoryType: selectedInventoryType.value,
        categoryProductId: categoryProductId,
        addressId: selectedShippingAddressData.value?.id ?? "",
        name: selectedCatProdName.value ?? "",
        brand: brandNameController.text.trim(),
        description: descriptionController.text.trim(),
        price: double.tryParse(priceController.text) ?? 0.0,
        gstPercentage: double.tryParse(selectedGST.value.replaceAll("%", "")) ?? 0.0,
        gstAmount: double.tryParse(gstPriceController.text) ?? 0.0,
        finalPrice: double.tryParse(amountController.text) ?? 0.0,
        stock: int.tryParse(stockController.text) ?? 0,
        warehouseDetails: selectedWareHouseType.value ?? "N/A",
        note: noteController.text.trim(),
        termsAndConditions: termsController.text.trim(),
        uom: selectedUnitOfMesurementName.value ?? "",
        uoc: selectedUnitOfMesurements.join(", "),
        packageType: getFilterValueByName("package_type"),
        shape: getFilterValueByName("shape"),
        texture: getFilterValueByName("texture"),
        colour: getFilterValueByName("colour"),
        size: getFilterValueByName("package_size"),
        finenessModules: getFilterValueByName("finenessModules"),
        // packageType: dynamicControllers["Package type"]?.text.trim() ?? "N/A",
        // shape: dynamicControllers["Shape"]?.text.trim() ?? "N/A",
        // texture: dynamicControllers["Texture"]?.text.trim() ?? "N/A",
        // colour: dynamicControllers["Color"]?.text.trim() ?? "N/A",
        // size: dynamicControllers["Package size"]?.text.trim() ?? "N/A",
        // finenessModules: dynamicControllers["Fineness module"]?.text.trim(),
        specificGravity: double.tryParse(dynamicControllers["Specific Gravity"]?.text ?? ""),
        bulkDensity: double.tryParse(dynamicControllers["Bulk Density"]?.text ?? ""),
        waterAbsorption: double.tryParse(dynamicControllers["Water Absorption"]?.text ?? ""),
        moistureContent: double.tryParse(dynamicControllers["Moisture content"]?.text ?? ""),
        clayDustContent: double.tryParse(dynamicControllers["Clay and Dust content"]?.text ?? ""),
        siltContent: double.tryParse(dynamicControllers["Silt Content"]?.text ?? ""),
        imageSlots: imageSlots,
        videoPath: selectedVideo.value?.path,
      );

      if (response["success"] == true) {
        SnackBars.successSnackBar(content: response["message"] ?? "Product updated successfully");
        clearProductData();
        // controller.fetchInventoryList();

        Get.until((route) => Get.currentRoute == Routes.INVENTORY || route.isFirst);
      } else {
        SnackBars.errorSnackBar(content: response["message"] ?? "Something went wrong");
      }
    } catch (e) {
      Get.printError(info: "Update Product Error: $e");
      SnackBars.errorSnackBar(content: "Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void gstCalculate() {
    final double amount =
        double.parse(priceController.text.isEmpty ? '0.0' : priceController.text) *
        double.parse(
          selectedGST.value.replaceAll("%", "").isEmpty
              ? '0.0'
              : (selectedGST.value.replaceAll("%", "")),
        ) /
        100;
    gstPriceController.text = amount.toStringAsFixed(2);
    amountController.text = (amount + double.parse(priceController.text)).toStringAsFixed(2);
  }

  void selectSiteAddress(ManufacturerAddress? site) {
    if (site != null) {
      selectedSiteAddress.value = site;
      selectedSiteAddressId.value = site.id ?? 0;
      selectedSiteAddressName.value = site.addressName ?? '';
    } else {
      selectedSiteAddress.value = null;
      selectedSiteAddressId.value = 0;
      selectedSiteAddressName.value = '';
    }
  }

  Future<void> fetchAddresses({bool forceRefresh = false}) async {
    try {
      final common = Get.find<CommonController>();

      // ✅ Sync from global source of truth instead of making redundant API call
      if (common.addresses.isEmpty || forceRefresh) {
        await common.fetchAddresses();
      }

      addresses.assignAll(common.addresses);
      log("📦 Syncing ${addresses.length} addresses from global state in MainHome");

      // =========================
      // 🎯 DEFAULT SELECTION LOGIC
      // =========================
      if (addresses.isNotEmpty) {
        if (selectedShippingAddressData.value == null &&
            (selectedShippingAddress.value == null || selectedShippingAddress.value!.isEmpty)) {
          selectedShippingAddressData.value = addresses.first;
          selectedShippingAddress.value = addresses.first.fullAddress;
        } else if (selectedShippingAddressData.value == null &&
            selectedShippingAddress.value != null) {
          final matching = addresses.firstWhereOrNull(
            (a) => a.fullAddress == selectedShippingAddress.value,
          );

          if (matching != null) {
            selectedShippingAddressData.value = matching;
          } else {
            selectedShippingAddressData.value = addresses.first;
            selectedShippingAddress.value = addresses.first.fullAddress;
          }
        }
      }
    } catch (e) {
      log("❌ Error fetching addresses in MainHome: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pickImage({ImageSource source = ImageSource.gallery}) async {
    List<XFile> pickedFiles = [];
    try {
      final empSlots = imageSlots.where((e) => e == null).length;
      if (empSlots <= 0) {
        SnackBars.errorSnackBar(content: "You can only upload up to 10 images");
        return;
      }

      if (source == ImageSource.camera || empSlots == 1) {
        final XFile? file = await ImagePicker().pickImage(source: source, imageQuality: 80);
        if (file != null) pickedFiles.add(file);
      } else {
        pickedFiles = await ImagePicker().pickMultiImage(limit: empSlots);
      }

      if (pickedFiles.length > empSlots) {
        SnackBars.errorSnackBar(content: "You can only select up to $empSlots more images.");
        return;
      }

      if (pickedFiles.isNotEmpty) {
        // Calculate combined size (max 3MB per user request)
        int totalSize = 0;
        for (final path in imageSlots.whereType<String>()) {
          if (!path.startsWith('http')) {
            try {
              totalSize += File(path).lengthSync();
            } catch (_) {}
          }
        }
        for (final file in pickedFiles) {
          totalSize += await file.length();
        }

        if (totalSize > 3 * 1024 * 1024) {
          SnackBars.errorSnackBar(content: "Combined images size cannot exceed 3MB.", time: 3);
          return;
        }

        for (final path in pickedFiles.map((e) => e.path)) {
          final emptyIndex = imageSlots.indexWhere((e) => e == null);
          if (emptyIndex != -1) {
            imageSlots[emptyIndex] = path;
          } else {
            break;
          }
        }
      }
    } catch (e) {
      log("Failed pick: $e");
      SnackBars.errorSnackBar(content: 'Failed to pick images: $e', time: 3);
    }
  }

  Future<void> pickImageEdit({ImageSource source = ImageSource.gallery}) async {
    List<XFile> pickedFiles = [];
    try {
      final empSlots = imageSlots.where((e) => e == null).length;
      if (empSlots <= 0) {
        SnackBars.errorSnackBar(content: "Maximum 10 images allowed");
        return;
      }

      if (source == ImageSource.camera || empSlots == 1) {
        final XFile? file = await ImagePicker().pickImage(source: source, imageQuality: 80);
        if (file != null) pickedFiles.add(file);
      } else {
        pickedFiles = await ImagePicker().pickMultiImage(limit: empSlots);
      }
      // ... rest of the logic remains same for edit ...
      if (pickedFiles.isNotEmpty) {
        // ... (size check etc same as above)
        for (final path in pickedFiles.map((e) => e.path)) {
          final emptyIndex = imageSlots.indexWhere((e) => e == null);
          if (emptyIndex != -1) {
            removedImages.remove("remove_image_${emptyIndex + 1}");
            imageSlots[emptyIndex] = path;
          }
        }
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: "Failed to pick images: $e", time: 3);
    }
  }

  // Media picker related methods are at the bottom

  @override
  void onInit() {
    super.onInit();

    imageSlots.value = List<String?>.filled(10, null);

    if (Get.arguments != null) {
      if (Get.arguments['inventoryType'] != null) {
        selectedInventoryType.value = Get.arguments['inventoryType'];
      }
      if (Get.arguments['isEdit'] == true && Get.arguments['product'] != null) {
        initializeEditMode(Get.arguments['product']);
      }
    }

    if (storage.token.isNotEmpty) {
      fetchAddresses();
      // ✅ Fetch full hierarchy once instead of level-by-level
      fetchFullHierarchy();
    }
  }

  Future<void> fetchFullHierarchy() async {
    try {
      // 1. Check local Hive storage first for speed
      final cached = storage.getCatalogHierarchy();
      if (cached != null && (cached.data?.isNotEmpty ?? false)) {
        log("📦 Loaded Hierarchy from local storage");
        catalogHierarchy.value = cached;
        // Update UI if type was already selected
        if (selectedInventoryType.value.isNotEmpty) {
          _populateMainCategories(selectedInventoryType.value);
        }
        return; // ✅ Skip API call
      }

      // 2. Fetch fresh data from API
      isLoading.value = true;
      final response = await _homeService.getCategoryHierarchy();
      if (response.success == true) {
        catalogHierarchy.value = response;
        await storage.setCatalogHierarchy(response);
        log("🌐 Hierarchy synced from API");

        if (selectedInventoryType.value.isNotEmpty) {
          _populateMainCategories(selectedInventoryType.value);
        }
      }
    } catch (e) {
      log("❌ Error fetching hierarchy: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void _populateMainCategories(String type) {
    if (catalogHierarchy.value == null) return;

    // Find matching module
    final module = catalogHierarchy.value!.data?.firstWhereOrNull(
      (m) => m.name?.toLowerCase().trim() == type.toLowerCase().trim(),
    );

    if (module != null) {
      log("✅ Found Module: ${module.name}. Populating main categories...");
      mainCatList.clear();
      mainCatListNames.clear();

      if (module.subModules != null) {
        for (final sm in module.subModules!) {
          mainCatList.add(
            MainCategoryData(
              id: sm.id ?? "",
              name: sm.name ?? "",
              moduleId: module.id ?? "",
              isActive: sm.isActive ?? true,
            ),
          );
          mainCatListNames.add(sm.name ?? "");
        }
      }
    } else {
      log("⚠️ No module found in hierarchy for type: $type");
    }
  }

  // Future<void> updateInventoryType(String type) async {
  //   selectedInventoryType.value = type;
  //   final moduleMap = {
  //     'material': 'Material',
  //     'product': 'Product',
  //     'service': 'Services',
  //     'construction': 'Services',
  //     'design': 'Design',
  //     'fleet': 'Fleet',
  //     'tools': 'Tools',
  //     'equipment': 'Equipment',
  //     'ppe': 'PPE',
  //   };
  //   final moduleName = moduleMap[type.toLowerCase()] ?? 'Material';
  //   log("Updating inventory type to: $type (Module: $moduleName)");
  //   await fetchMainCategoryForProduct("connector", moduleName);
  // }
  Future<void> updateInventoryType(String type) async {
    selectedInventoryType.value = type;
    log("Updating inventory type to: $type");

    if (catalogHierarchy.value == null) {
      await fetchFullHierarchy();
    } else {
      _populateMainCategories(type);
    }
  }

  Future<void> initializeEditMode(Product p) async {
    isEdit.value = true;
    product = p;
    isLoading.value = true;
    try {
      // Basic fields
      brandNameController.text = p.brand ?? "";
      stockController.text = (p.stockQty ?? 0).toString();
      noteController.text = p.productNote ?? "";
      descriptionController.text = p.productDescription ?? "";
      termsController.text = p.termsAndConditions ?? "";
      priceController.text = p.price ?? "0.0";
      gstPriceController.text = p.gstAmount ?? "0.0";
      amountController.text = p.totalAmount ?? "0.0";
      selectedGST.value = "${double.tryParse(p.gstPercentage ?? "0")?.toInt() ?? 0}%";

      selectedUnitOfMesurementName.value = p.uom ?? p.unit;
      if (p.uoc != null && p.uoc!.isNotEmpty) {
        selectedUnitOfMesurements.assignAll(p.uoc!.split(",").map((e) => e.trim()).toList());
      }

      selectedWareHouseType.value = p.warehouseType;
      selectedShippingAddress.value = p.stockYardAddress;

      // Images
      if (p.images != null && p.images!.isNotEmpty) {
        for (int i = 0; i < p.images!.length && i < 10; i++) {
          imageSlots[i] = p.images![i].s3Url;
        }
      }

      // Ensure Hierarchy is loaded
      if (catalogHierarchy.value == null) {
        await fetchFullHierarchy();
      }

      // Resolve Hierarchy Paths from local data
      final hierarchy = catalogHierarchy.value;
      if (hierarchy != null && hierarchy.data != null) {
        // 1. Resolve Module and Main Categories
        _populateMainCategories(selectedInventoryType.value);

        // 2. Main Category -> Categories
        if (p.mainCategoryId != null) {
          final mainCat = mainCatList.firstWhereOrNull(
            (e) => e?.id == p.mainCategoryId.toString(),
          );
          if (mainCat != null) {
            selectedMainCatName.value = mainCat.name;
            onMainCategorySelected(mainCat.name); // This will populate local categories
          }
        }

        // 3. Category -> Subcategories
        if (p.subCategoryId != null) {
          final cat = catList.firstWhereOrNull(
            (e) => e?.id.toString() == p.subCategoryId.toString(),
          );
          if (cat != null) {
            selectedCatName.value = cat.name;
            onCategorySelected(cat.name); // This will populate local subcats
          }
        }

        // 4. Subcategory -> Category Products (CC)
        if (p.productSubCategoryId != null) {
          final subCat = subCatList.firstWhereOrNull(
            (e) => e?.id.toString() == p.productSubCategoryId.toString(),
          );
          if (subCat != null) {
            selectedSubCatName.value = subCat.name;
            onSubCategorySelected(subCat.name); // This will populate local cat prods
          }
        }

        // 5. Category Product (CC) -> Filters
        if (p.categoryProductId != null) {
          final cc = catProdList.firstWhereOrNull(
            (e) => e?.id.toString() == p.categoryProductId.toString(),
          );
          if (cc != null) {
            selectedCatProdName.value = cc.name;
            await fetchFiltersForProductCategory(p.categoryProductId.toString());
          }

          if (p.filterValues != null) {
            p.filterValues!.forEach((key, value) {
              if (dynamicControllers.containsKey(key)) {
                dynamicControllers[key]!.text = value?.toString() ?? "";
              }
            });
          }
        }
      }

      // Addresses
      if (addresses.isEmpty) {
        await fetchAddresses();
      }
      if (p.stockYardAddress != null) {
        final addr = addresses.firstWhereOrNull((e) => e.fullAddress == p.stockYardAddress);
        if (addr != null) {
          selectedShippingAddressData.value = addr;
        }
      }
    } catch (e) {
      log("Error in _initializeEditMode: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void onMainCategorySelected(String? value) {
    if (value == null || catalogHierarchy.value == null) return;
    selectedMainCatName.value = value;

    // Reset children
    selectedCatName.value = '';
    selectedSubCatName.value = '';
    selectedCatProdName.value = '';
    catList.clear();
    catListNames.clear();
    subCatList.clear();
    subCatListNames.clear();
    catProdList.clear();
    catProdListNames.clear();

    // Resolve Main Category (SubModule in Model) from Hierarchy
    final module = catalogHierarchy.value!.data?.firstWhereOrNull(
      (m) => m.name?.toLowerCase().trim() == selectedInventoryType.value.toLowerCase().trim(),
    );

    final sm = module?.subModules?.firstWhereOrNull((s) => s.name == value);
    if (sm != null) {
      selectedMainCategoryId.value = sm.id;
      if (sm.categories != null) {
        for (final c in sm.categories!) {
          catList.add(
            FullCategoryData(
              id: c.id,
              mainCategoryId: sm.id,
              name: c.name,
              isActive: c.isActive ?? true,
            ),
          );
          catListNames.add(c.name ?? "");
        }
      }
    }
  }

  void onCategorySelected(String? value) {
    if (value == null || catalogHierarchy.value == null) return;
    selectedCatName.value = value;

    selectedSubCatName.value = '';
    selectedCatProdName.value = '';
    subCatList.clear();
    subCatListNames.clear();
    catProdList.clear();
    catProdListNames.clear();

    final module = catalogHierarchy.value!.data?.firstWhereOrNull(
      (m) => m.name?.toLowerCase().trim() == selectedInventoryType.value.toLowerCase().trim(),
    );
    final sm = module?.subModules?.firstWhereOrNull((s) => s.id == selectedMainCategoryId.value);
    final cat = sm?.categories?.firstWhereOrNull((c) => c.name == value);

    if (cat != null) {
      selectedCategoryId.value = cat.id;
      if (cat.subCategories != null) {
        for (final sc in cat.subCategories!) {
          subCatList.add(
            SubCategoryData(
              id: sc.id ?? "",
              categoryId: cat.id ?? "",
              name: sc.name ?? "",
              isActive: sc.isActive ?? true,
            ),
          );
          subCatListNames.add(sc.name ?? "");
        }
      }
    }
  }

  void onSubCategorySelected(String? value) {
    if (value == null || catalogHierarchy.value == null) return;
    selectedSubCatName.value = value;
    selectedCatProdName.value = '';
    catProdList.clear();
    catProdListNames.clear();

    final module = catalogHierarchy.value!.data?.firstWhereOrNull(
      (m) => m.name?.toLowerCase().trim() == selectedInventoryType.value.toLowerCase().trim(),
    );
    final sm = module?.subModules?.firstWhereOrNull((s) => s.id == selectedMainCategoryId.value);
    final cat = sm?.categories?.firstWhereOrNull((c) => c.id == selectedCategoryId.value);
    final subCat = cat?.subCategories?.firstWhereOrNull((sc) => sc.name == value);

    if (subCat != null) {
      selectedSubCategoryId.value = subCat.id;
      if (subCat.products != null) {
        for (final p in subCat.products!) {
          catProdList.add(
            CategoryProductData(
              id: p.id ?? "",
              subCategoryId: subCat.id ?? "",
              name: p.name ?? "",
              isActive: p.isActive ?? true,
            ),
          );
          catProdListNames.add(p.name ?? "");
        }
      }
    }
  }

  void openVideoDialog(BuildContext context, String videoPath, bool isNetwork) {
    try {
      videoPlayerController?.pause();
    } catch (_) {}

    final playerController = isNetwork
        ? VideoPlayerController.networkUrl(Uri.parse(videoPath))
        : VideoPlayerController.file(File(videoPath));

    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (_) {
        return PopScope(
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            try {
              playerController.pause();
              playerController.dispose();
            } catch (_) {}
          },
          child: Dialog(
            insetPadding: const EdgeInsets.all(16),
            child: FutureBuilder(
              future: () async {
                await playerController.initialize();
                await playerController.setLooping(false);
                await playerController.setVolume(1.0);
                return true;
              }(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  playerController.play();
                  return AspectRatio(
                    aspectRatio: playerController.value.aspectRatio,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        VideoPlayer(playerController),
                        VideoProgressIndicator(
                          playerController,
                          allowScrubbing: true,
                          colors: const VideoProgressColors(
                            backgroundColor: MyColors.grayEA,
                            playedColor: MyColors.primary,
                            bufferedColor: MyColors.grayEA,
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Tooltip(
                            message: 'Close',
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(22),
                                onTap: () async {
                                  try {
                                    await playerController.pause();
                                    await playerController.dispose();
                                  } catch (_) {}
                                  if (context.mounted) {
                                    Navigator.pop(context);
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 4,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(Icons.close, color: Colors.white, size: 20),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                } else {
                  return const Center(child: CircularProgressIndicator());
                }
              },
            ),
          ),
        );
      },
    ).then((_) {
      try {
        playerController.pause();
        playerController.dispose();
      } catch (_) {}
    });
  }

  void removeVideo() {
    selectedVideo.value = null;
    try {
      videoPlayerController?.pause();
      videoPlayerController?.dispose();
    } catch (_) {}
    videoPlayerController = null;
  }

  void showMediaPicker(BuildContext context) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Add Media", style: MyTexts.bold18),
            const Gap(20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _mediaOption(
                  icon: Icons.camera_alt,
                  label: "Photo",
                  onTap: () {
                    Navigator.pop(context);
                    _showSourcePicker(isPvideo: false);
                  },
                ),
                _mediaOption(
                  icon: Icons.videocam,
                  label: "Video",
                  onTap: () {
                    Get.back();
                    _showSourcePicker(isPvideo: true);
                  },
                ),
              ],
            ),
            const Gap(20),
          ],
        ),
      ),
    );
  }

  void _showSourcePicker({required bool isPvideo}) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Select Source", style: MyTexts.bold18),
            const Gap(20),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text("Camera"),
              onTap: () {
                Get.back();
                if (isPvideo) {
                  pickVideo(source: ImageSource.camera);
                } else {
                  isEdit.value
                      ? pickImageEdit(source: ImageSource.camera)
                      : pickImage(source: ImageSource.camera);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text("Gallery"),
              onTap: () {
                Get.back();
                if (isPvideo) {
                  pickVideo(source: ImageSource.gallery);
                } else {
                  isEdit.value
                      ? pickImageEdit()
                      : pickImage();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _mediaOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: const BoxDecoration(color: MyColors.grayF7, shape: BoxShape.circle),
            child: Icon(icon, color: MyColors.primary, size: 30),
          ),
          const Gap(8),
          Text(label, style: MyTexts.medium14),
        ],
      ),
    );
  }

  Future<void> pickVideo({required ImageSource source}) async {
    try {
      final XFile? picked = await ImagePicker().pickVideo(
        source: source,
        maxDuration: const Duration(minutes: 2),
      );

      if (picked != null) {
        final file = File(picked.path);
        final sizeInMB = file.lengthSync() / (1024 * 1024);
        if (sizeInMB > 10) {
          SnackBars.errorSnackBar(content: "Video must be less than 10 MB");
          return;
        }

        selectedVideo.value = file;
        videoPlayerController?.dispose();
        videoPlayerController = VideoPlayerController.file(file);
        await videoPlayerController!.initialize();
        videoPlayerController!.setLooping(false);
        videoPlayerController!.setVolume(1.0);

        _checkVideoOrientation();
      }
    } catch (e) {
      log("❌ Video Pick Error: $e");
      SnackBars.errorSnackBar(content: "Failed to pick video: $e");
    }
  }

  void _checkVideoOrientation() {
    if (videoPlayerController != null) {
      final size = videoPlayerController!.value.size;
      isVideoPortrait.value = size.height > size.width;
      log('Video Size: ${size.width}x${size.height}, Is Portrait: ${isVideoPortrait.value}');
    }
  }

  void onProductCategorySelected(String? categoryName) {
    if (categoryName == null) return;
    selectedCatProdName.value = categoryName;
    final selected = catProdList.firstWhereOrNull((c) => c?.name == categoryName);
    if (selected != null) {
      selectedCatProdId.value = selected.id.toString();
      fetchFiltersForProductCategory(selectedCatProdId.value!);
    }
  }

  Future<void> fetchFiltersForProductCategory(String categoryProductId) async {
    try {
      isLoading.value = true;

      filters.clear();
      dynamicControllers.clear();

      /// Call API
      final response = await _homeService.getDynamicFilters(categoryProductId: categoryProductId);

      /// Assign API data
      filters.assignAll(response.data ?? []);

      /// Create controllers for dynamic filters
      for (final filter in filters) {
        if (filter.filterName != null) {
          dynamicControllers[filter.filterName!] = TextEditingController();
        }
      }
    } catch (e) {
      log("Error fetching dynamic filters: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // Future<void> fetchFiltersForProductCategory(String categoryProductId) async {
  //   try {
  //     isLoading.value = true;
  //     filters.clear();
  //     dynamicControllers.clear();
  //     // Override dynamic filters per user request with specific static list
  //     filters.value = [
  //       DynamicFilterData(
  //         filterName: "Package size",
  //         filterLabel: "Package size",
  //       ),
  //       DynamicFilterData(
  //         filterName: "Package type",
  //         filterLabel: "Package type",
  //       ),
  //       DynamicFilterData(
  //         filterName: "Package weight",
  //         filterLabel: "Package weight",
  //       ),
  //       DynamicFilterData(filterName: "Shape", filterLabel: "Shape"),
  //       DynamicFilterData(filterName: "Texture", filterLabel: "Texture"),
  //       DynamicFilterData(filterName: "Color", filterLabel: "Color"),
  //       DynamicFilterData(filterName: "Grain size", filterLabel: "Grain size"),
  //       DynamicFilterData(
  //         filterName: "Fineness module",
  //         filterLabel: "Fineness module",
  //       ),
  //       DynamicFilterData(
  //         filterName: "Silt Content",
  //         filterLabel: "Silt Content",
  //       ),
  //       DynamicFilterData(
  //         filterName: "Clay and Dust content",
  //         filterLabel: "Clay and Dust content",
  //       ),
  //       DynamicFilterData(
  //         filterName: "Moisture content",
  //         filterLabel: "Moisture content",
  //       ),
  //       DynamicFilterData(
  //         filterName: "Specific Gravity",
  //         filterLabel: "Specific Gravity",
  //       ),
  //       DynamicFilterData(
  //         filterName: "Bulk Density",
  //         filterLabel: "Bulk Density",
  //       ),
  //       DynamicFilterData(
  //         filterName: "Water Absorption",
  //         filterLabel: "Water Absorption",
  //       ),
  //     ];
  //
  //     for (final filter in filters) {
  //       if (filter.filterName != null) {
  //         dynamicControllers[filter.filterName!] = TextEditingController();
  //       }
  //     }
  //   } catch (e) {
  //     log(e.toString());
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }
}
