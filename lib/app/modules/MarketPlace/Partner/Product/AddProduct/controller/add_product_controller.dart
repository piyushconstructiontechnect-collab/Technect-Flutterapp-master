/*
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:construction_technect/app/core/utils/common_fun.dart';
import 'package:construction_technect/app/core/utils/globals.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/widgets/success_screen.dart';
import 'package:construction_technect/app/data/CommonController.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/CategoryModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/ProfileModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/category_product_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/main_category_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/subcategory_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/services/HomeService.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Product/AddProduct/models/MainCategoryModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Product/AddProduct/models/ProductModelForCategory.dart'
    hide ProductSubCategory;
import 'package:construction_technect/app/modules/MarketPlace/Partner/Product/AddProduct/models/SubCategoryModel.dart'
    hide SubCategory;
import 'package:construction_technect/app/modules/MarketPlace/Partner/Product/AddProduct/models/get_filter_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Product/AddProduct/service/AddProductService.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Product/ProductManagement/model/product_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/AddDeliveryAddress/models/delivery_address_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/AddDeliveryAddress/services/delivery_address_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

class AddProductController extends GetxController {
  final formKey1 = GlobalKey<FormState>();
  final formKey2 = GlobalKey<FormState>();
  final formKey3 = GlobalKey<FormState>();

  final HomeService _homeService = Get.find<HomeService>();

  RxList<MainCategoryData?> mainCatList = <MainCategoryData?>[].obs;

  RxList<CategoryData?> catList = <CategoryData?>[].obs;
  RxList<SubCategoryData?> subCatList = <SubCategoryData?>[].obs;
  RxList<CategoryProductData?> catProdList = <CategoryProductData?>[].obs;

  final pageController = PageController();
  Product product = Product();

  RxList addProduct = [
    "1.Basic Product Details",
    "2.Pricing & Units",
    "3.Technical Specifications",
  ].obs;
  RxList<String?> imageSlots = List<String?>.filled(10, null).obs;
  RxList<DeliveryAddressData> addresses = <DeliveryAddressData>[].obs;
  Rxn<DeliveryAddressData> selectedShippingAddressData = Rxn<DeliveryAddressData>();
  Map<String, String> removedImages = {};

  RxList<ManufacturerAddress> siteLocations = <ManufacturerAddress>[].obs;
  RxInt selectedSiteAddressId = 0.obs;
  RxString selectedSiteAddressName = ''.obs;
  Rxn<ManufacturerAddress> selectedSiteAddress = Rxn<ManufacturerAddress>();
  Rxn<String> selectedShippingAddress = Rxn<String>();
  RxBool isOutStock = true.obs;
  final productCodeController = TextEditingController();
  final noteStockController = TextEditingController();
  final noteController = TextEditingController();
  final amountController = TextEditingController();
  final brandNameController = TextEditingController();
  final productNameController = TextEditingController();
  final stockController = TextEditingController();
  final priceController = TextEditingController();
  final gstController = TextEditingController();
  final gstPriceController = TextEditingController();
  final termsController = TextEditingController();

  final stockYardAddressController = TextEditingController();

  // ---------------- DropDown Data ----------------
  RxList<MainCategory> mainCategories = <MainCategory>[].obs;
  RxList<SubCategory> subCategories = <SubCategory>[].obs;
  RxList<CategoryProduct> productsList = <CategoryProduct>[].obs;
  RxList<ProductSubCategory> subProductsList = <ProductSubCategory>[].obs;

  // ------------------ Drop Down Selection ---------------

  RxList<FilterData> filters = <FilterData>[].obs;

  // Reactive name lists for dropdowns
  RxList<String> mainCategoryNames = <String>[].obs;
  RxList<String> subCategoryNames = <String>[].obs;
  RxList<String> productNames = <String>[].obs;
  RxList<String> subProductNames = <String>[].obs;
  Rxn<String> selectedWareHouseType = Rxn<String>();

  RxList<String> gstList = <String>["5%", "12%", "18%", "28%"].obs;

  // ---------------- Selections ----------------
  Rxn<String> selectedMainCategory = Rxn<String>();
  Rxn<String> selectedSubCategory = Rxn<String>();
  Rxn<String> selectedProduct = Rxn<String>();
  Rxn<String> selectedSubProduct = Rxn<String>();
  Rxn<String> selectedMainCategoryId = Rxn<String>();
  Rxn<String> selectedSubCategoryId = Rxn<String>();
  Rxn<String> selectedProductId = Rxn<String>();
  Rxn<String> selectedSubProductId = Rxn<String>();
  Rxn<String> selectedGST = Rxn<String>();

  // ---------------- State ----------------
  RxBool showExtraFields = false.obs;
  RxList<String> pickedFilePathList = <String>[].obs;
  RxBool isEnabled = true.obs;
  RxBool isLoading = false.obs;

  final AddProductService _service = AddProductService();
  bool isEdit = false;
  final VoidCallback? onApiCall = Get.arguments != null
      ? Get.arguments['onApiCall']
      : () {};

  Future<void> _fetchSiteAddresses() async {
    siteLocations.value =
        Get.find<CommonController>().profileData.value.data?.addresses ?? [];
    // Sync selected site address after loading
    _syncSelectedSiteAddress();
  }

  void _syncSelectedSiteAddress() {
    if (selectedSiteAddressId.value > 0) {
      final site = siteLocations.firstWhereOrNull(
        (s) => s.id == selectedSiteAddressId.value,
      );
      selectedSiteAddress.value = site;
      if (site != null) {
        selectedSiteAddressName.value = site.addressName ?? '';
      }
    } else {
      selectedSiteAddress.value = null;
      selectedSiteAddressName.value = '';
    }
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

  Future<void> fetchAddresses() async {
    try {
      final common = Get.find<CommonController>();
      
      // ✅ Sync from global source of truth instead of making redundant API call
      if (common.addresses.isEmpty) {
        await common.fetchAddresses();
      }

      addresses.assignAll(common.addresses);
      log("📦 Syncing ${addresses.length} addresses from global state");

      // Maintain selection if already chosen, or set default
      if (addresses.isNotEmpty && selectedShippingAddress.value == null) {
        selectedShippingAddressData.value = addresses.first;
        selectedShippingAddress.value = addresses.first.fullAddress;
      }
    } catch (e) {
      log("❌ Error fetching addresses in AddProduct: $e");
    }
  }

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null) {
      isEdit = args['isEdit'] ?? false;
      product = args['product'] ?? Product();
      if (isEdit == true) {
        WidgetsBinding.instance.addPostFrameCallback((val) async {
          selectedVideo.value = File("abc");
          videoPlayerController?.dispose();
          videoPlayerController = VideoPlayerController.networkUrl(
            Uri.parse(APIConstants.bucketUrl + product.productVideo.toString()),
          );
          await videoPlayerController!.initialize();
          videoPlayerController!.setLooping(false);
          videoPlayerController!.setVolume(1.0);
          _checkVideoOrientation();
        });
      }

      _initializeEditMode();
    }
    fetchAddresses();
    initCalled();
  }

  Future<void> initCalled() async {
    await fetchMainCategories();
    if (isEdit && product.subCategoryId != null) {
      _storedFilterValues = product.filterValues;
      await fetchSubCategories(product.mainCategoryId ?? 0);
      await fetchProducts(product.subCategoryId ?? 0);
      await getFilter(product.categoryProductId ?? 0);
      selectedMainCategory.value = product.mainCategoryName ?? '';
      selectedSubCategory.value = product.subCategoryName ?? '';
      selectedProduct.value = product.categoryProductName ?? '';
      selectedSubProduct.value = product.productSubCategoryName ?? '';
      selectedMainCategoryId.value = (product.mainCategoryId ?? 0).toString();
      selectedSubCategoryId.value = (product.subCategoryId ?? 0).toString();
      selectedProductId.value = (product.categoryProductId ?? 0).toString();
      selectedSubProductId.value = (product.productSubCategoryId ?? 0)
          .toString();
    }
  }

  void _initializeEditMode() {
    productNameController.text = product.productName ?? '';
    productCodeController.text = product.productCode ?? '';
    amountController.text = product.totalAmount ?? '';
    noteController.text = product.productNote ?? '';
    isOutStock.value = !(product.outOfStock ?? false);
    stockController.text = product.stockQty?.toString() ?? '';
    priceController.text = product.price ?? '';
    if ((product.gstPercentage ?? "").isNotEmpty) {
      selectedGST.value = "${product.gstPercentage?.split(".").first}%";
    }
    if ((product.stockYardAddress ?? "").isNotEmpty) {
      stockYardAddressController.text = product.stockYardAddress ?? "";
    }
    gstPriceController.text = product.gstAmount ?? '';
    termsController.text = product.termsAndConditions ?? '';
    brandNameController.text = product.brand ?? '';
    selectedWareHouseType.value = product.warehouseType ?? '';

    if ((product.images ?? []).isNotEmpty) {
      for (final image in product.images!) {
        pickedFilePathList.add("${APIConstants.bucketUrl}${image.s3Key!}");
      }
    }
    imageSlots.value = List<String?>.filled(5, null);

    final existingImages = product.images ?? [];
    for (int i = 0; i < existingImages.length && i < 5; i++) {
      imageSlots[i] = "${APIConstants.bucketUrl}${existingImages[i].s3Key!}";
    }
  }

  void removeImageAt(int index) {
    if (imageSlots[index] != null) {
      log("Removed");
      removedImages["remove_image_${index + 1}"] = "remove";
      imageSlots[index] = null;
    }
  }

  Map<String, dynamic>? _storedFilterValues;

  @override
  void onClose() {
    productNameController.dispose();
    priceController.dispose();
    gstController.dispose();
    gstPriceController.dispose();
    termsController.dispose();
    try {
      videoPlayerController?.pause();
      videoPlayerController?.dispose();
    } catch (_) {}
    super.onClose();
  }

  // ---------------- Main Category ----------------
  void onMainCategorySelected(String? categoryName) {
    if (categoryName == null) {
      subCategories.clear();
      subCategoryNames.clear();
      selectedSubCategory.value = null;
      productsList.clear();
      subProductsList.clear();
      productNames.clear();
      subProductNames.clear();
      selectedProduct.value = null;
      selectedMainCategory.value = null;
      return;
    }

    selectedMainCategory.value = categoryName;

    final selected = mainCategories.firstWhereOrNull(
      (c) => c.name == categoryName,
    );
    selectedMainCategoryId.value = '${selected?.id ?? 0}';
    if (selected != null) {
      fetchSubCategories(selected.id ?? 0);
    }
  }

  // ---------------- SubCategory ----------------
  Future<void> onSubCategorySelected(String? subCategoryName) async {
    if (subCategoryName == null) {
      selectedSubCategory.value = null;
      productsList.clear();
      subProductsList.clear();
      productNames.clear();
      subProductNames.clear();
      selectedProduct.value = null;
      subCategoryNames.clear();
      return;
    }

    selectedSubCategory.value = subCategoryName;

    final selectedSub = subCategories.firstWhereOrNull(
      (s) => s.name == subCategoryName,
    );
    selectedSubCategoryId.value = '${selectedSub?.id ?? 0}';

    if (selectedSub != null) {
      await fetchProducts(selectedSub.id ?? 0);
    }
  }

  // ---------------- Products ----------------
  Future<void> fetchProducts(int subCategoryId) async {
    try {
      isLoading(true);
      final result = await _service.productsBySubCategory(subCategoryId);

      if ((result.success) == true) {
        productsList.value = result.data ?? [];
        productNames.value =
            result.data
                ?.map((e) => e.name)
                .where((name) => name != null)
                .cast<String>()
                .toList() ??
            [];
        if ((result.data ?? []).isNotEmpty) {
          subProductsList.value =
              result.data?.first.productSubCategories ?? <ProductSubCategory>[];
          final firstProduct = result.data!.first;
          subProductNames.value =
              firstProduct.productSubCategories
                  ?.map((sub) => sub.name)
                  .whereType<String>()
                  .toList() ??
              [];
        } else {
          subProductNames.clear();
        }

        selectedProduct.value = null;
      } else {
        productsList.clear();
        subProductsList.clear();
        productNames.clear();
        subProductNames.clear();
        selectedProduct.value = null;
      }
    } catch (e) {
      productsList.clear();
      subProductsList.clear();
      productNames.clear();
      subProductNames.clear();
      selectedProduct.value = null;
    } finally {
      isLoading(false);
    }
  }

  Map<String, TextEditingController> dynamicControllers = {};
  final Map<String, Rxn<String>> dropdownValues = {};
  final Map<String, RxList<String>> multiDropdownValues = {};

  Future<void> getFilter(int subCategoryId) async {
    try {
      isLoading(true);
      final result = await _service.getFilter(subCategoryId);

      if (result.success == true) {
        filters.value = (result.data!).map((e) => e).toList();
        for (final FilterData filter in filters) {
          if (filter.filterType == 'dropdown') {
            dropdownValues[filter.filterName ?? ''] = Rxn<String>();
          } else if (filter.filterType == 'dropdown_multiple') {
            multiDropdownValues[filter.filterName ?? ''] = <String>[].obs;
          } else {
            dynamicControllers[filter.filterName ?? ''] =
                TextEditingController();
          }
        }

        if (isEdit &&
            _storedFilterValues != null &&
            _storedFilterValues!.isNotEmpty) {
          _populateFilterControllers();
        }
      } else {
        filters.clear();
      }
      isLoading(false);
    } catch (e) {
      isLoading(false);
      filters.clear();
    } finally {
      isLoading(false);
    }
  }

  void _populateFilterControllers() {
    if (_storedFilterValues == null || _storedFilterValues!.isEmpty) return;

    try {
      final Map<String, dynamic> filterValues = _storedFilterValues!;

      filterValues.forEach((key, value) {
        dynamic actualValue;

        if (value is Map<String, dynamic>) {
          actualValue = value['value'];
        } else {
          actualValue = value;
        }

        if (actualValue is String &&
            actualValue.trim().startsWith('[') &&
            actualValue.trim().endsWith(']')) {
          try {
            actualValue = jsonDecode(actualValue);
          } catch (_) {}
        }

        if (actualValue == null) return;

        if (dynamicControllers.containsKey(key)) {
          if (actualValue is List) {
            dynamicControllers[key]!.text = actualValue.join(', ');
          } else {
            dynamicControllers[key]!.text = actualValue.toString();
          }
        } else if (dropdownValues.containsKey(key)) {
          if (actualValue is String) {
            dropdownValues[key]!.value = actualValue;
          } else if (actualValue is List && actualValue.isNotEmpty) {
            dropdownValues[key]!.value = actualValue.first.toString();
          }
        } else if (multiDropdownValues.containsKey(key)) {
          final listValue = (actualValue is List)
              ? actualValue.map((e) => e.toString()).toList()
              : [actualValue.toString()];

          multiDropdownValues[key]!.assignAll(listValue);
        }
      });
    } catch (e) {
      log('Error parsing stored filter values: $e');
    }
  }

  Future<void> onProductSelected(String? productName) async {
    selectedProduct.value = productName;
    final selectedCategorySub = productsList.firstWhereOrNull(
      (s) => s.name == productName,
    );
    selectedProductId.value = '${selectedCategorySub?.id ?? 0}';
    await getFilter(selectedCategorySub?.id ?? 0);
  }

  Future<void> onSubProductSelected(String? productName) async {
    selectedSubProduct.value = productName;
    final selectedCategorySub = subProductsList.firstWhereOrNull(
      (s) => s.name == productName,
    );
    selectedSubProductId.value = '${selectedCategorySub?.id ?? 0}';
  }

  Future<void> fetchMainCategories() async {
    try {
      isLoading(true);
      final result = await _service.mainCategory();
      if ((result.success) == true) {
        mainCategories.value = result.data ?? [];
        mainCategoryNames.value =
            result.data
                ?.map((e) => e.name)
                .where((name) => name != null)
                .cast<String>()
                .toList() ??
            [];
      } else {
        mainCategories.clear();
        mainCategoryNames.clear();
      }
    } catch (e) {
      mainCategories.clear();
      mainCategoryNames.clear();
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchSubCategories(int mainCategoryId) async {
    try {
      isLoading(true);
      final result = await _service.subCategory(mainCategoryId);
      if ((result.success) == true) {
        subCategories.value = result.data ?? <SubCategory>[];
        subCategoryNames.value =
            result.data
                ?.map((e) => e.name)
                .where((name) => name != null)
                .cast<String>()
                .toList() ??
            [];
      } else {
        subCategories.clear();
        subCategoryNames.clear();
      }

      selectedSubCategory.value = null;
      productsList.clear();
      subProductsList.clear();
      productNames.clear();
      subProductNames.clear();
      selectedProduct.value = null;
    } catch (e) {
      subCategories.clear();
      subCategoryNames.clear();
      productsList.clear();
      subProductsList.clear();
      productNames.clear();
      subProductNames.clear();

      selectedProduct.value = null;
    } finally {
      isLoading(false);
    }
  }

  void submitProduct(GlobalKey<FormState> formKey) {
    showExtraFields.value = true;
    createProductValidation(formKey);
  }

  void gstCalculate() {
    final double amount =
        double.parse(
          priceController.text.isEmpty ? '0.0' : priceController.text,
        ) *
        double.parse(
          selectedGST.value.toString().replaceAll("%", "").isEmpty
              ? '0.0'
              : (selectedGST.value.toString().replaceAll("%", "")),
        ) /
        100;
    gstPriceController.text = amount.toStringAsFixed(2);
    amountController.text = (amount + double.parse(priceController.text))
        .toStringAsFixed(2);
  }

  Future<void> pickImage() async {
    List<XFile> results = [];
    try {
      final remainingSlots = 5 - pickedFilePathList.length;
      log("RS $remainingSlots PFL ${pickedFilePathList.length}");
      if (remainingSlots <= 0) {
        SnackBars.errorSnackBar(content: "You can only upload up to 5 images");
        return;
      }

      if (remainingSlots == 1) {
        // 🔴 Android requires single picker
        final XFile? file = await ImagePicker().pickImage(
          source: ImageSource.gallery,
        );
        if (file != null) {
          results.add(file);
        }
      } else {
        // ✅ Multi image picker (limit >= 2)
        results = await ImagePicker().pickMultiImage(limit: remainingSlots);
      }

      if (results.length > remainingSlots) {
        SnackBars.errorSnackBar(
          content: "You can only upload up to $remainingSlots images",
        );
        return;
      }

      if (results.isNotEmpty) {
        pickedFilePathList.addAll(results.map((e) => e.path));
      }
    } catch (e) {
      log("Failed pick");
      SnackBars.errorSnackBar(content: 'Failed to pick images: $e', time: 3);
    }
  }

  Future<void> pickImageEdit() async {
    List<XFile> pickedFiles = [];
    try {
      final empSlots = imageSlots.where((e) => e == null).length;
      log("Empty $empSlots");

      if (empSlots <= 0) {
        SnackBars.errorSnackBar(content: "Maximum 5 images allowed");
        return;
      }

      if (empSlots == 1) {
        // 🔴 Android requires single picker
        final XFile? file = await ImagePicker().pickImage(
          source: ImageSource.gallery,
        );
        if (file != null) {
          pickedFiles.add(file);
        }
      } else {
        // ✅ Multi image picker (limit >= 2)
        pickedFiles = await ImagePicker().pickMultiImage(limit: empSlots);
      }

      if (pickedFiles.length > empSlots) {
        SnackBars.errorSnackBar(
          content: "You can only select up to $empSlots more images.",
        );
        // You must exit the function here to prevent processing the excess images.
        return;
      }
      if (pickedFiles.isNotEmpty) {
        final toRemove = <String>[];
        removedImages.forEach((key, value) {
          final index = int.parse(key.split('_').last) - 1;
          if (index >= 0 &&
              index < imageSlots.length &&
              imageSlots[index] != null) {
            toRemove.add(key);
          }
        });
        for (final key in toRemove) {
          removedImages.remove(key);
        }
        for (final path in pickedFiles.map((e) => e.path)) {
          final emptyIndex = imageSlots.indexWhere((e) => e == null);
          if (emptyIndex != -1) {
            removedImages.remove("remove_image_${emptyIndex + 1}");
            imageSlots[emptyIndex] = path;
          } else {
            break;
          }
        }
        final hasAnyImage = imageSlots.any((e) => e != null && e.isNotEmpty);
        if (hasAnyImage) {
          removedImages.removeWhere((key, _) {
            final index = int.parse(key.split('_').last) - 1;
            return index >= 0 &&
                index < imageSlots.length &&
                imageSlots[index] != null;
          });
        }
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: "Failed to pick images: $e", time: 3);
    }
  }

  void createProductValidation(GlobalKey<FormState> formKey) {
    final form = formKey.currentState;

    if (form != null && !form.validate()) {
      return;
    }

    if (isEdit) {
      updateProduct();
    } else {
      navigate();
    }
  }

  Map<String, dynamic> buildFilterValues() {
    final Map<String, dynamic> filterValues = {};

    for (final filter in filters) {
      final filterName = filter.filterName ?? '';
      if (filterName.isEmpty) continue;

      if (filter.filterType == 'dropdown') {
        final selectedValue = dropdownValues[filterName]?.value;
        if (selectedValue != null && selectedValue.isNotEmpty) {
          filterValues[filterName] = selectedValue;
        }
      } else if (filter.filterType == 'dropdown_multiple') {
        final selectedList = multiDropdownValues[filterName];
        if (selectedList != null && selectedList.isNotEmpty) {
          filterValues[filterName] = selectedList.toList();
        }
      } else {
        final textValue = dynamicControllers[filterName]?.text.trim();
        if (textValue != null && textValue.isNotEmpty) {
          filterValues[filterName] = textValue;
        }
      }
    }

    return filterValues;
  }

  Map<String, dynamic> buildFilterValues2() {
    final Map<String, dynamic> filterValues = {};

    for (final filter in filters) {
      final filterName = filter.filterName ?? '';
      if (filterName.isEmpty) continue;

      String? value;

      if (filter.filterType == 'dropdown') {
        final selectedValue = dropdownValues[filterName]?.value;
        if (selectedValue != null && selectedValue.isNotEmpty) {
          value = selectedValue;
        }
      }
      if (filter.filterType == 'dropdown_multiple') {
        final selectedList = multiDropdownValues[filterName];
        if (selectedList != null && selectedList.isNotEmpty) {
          filterValues[filterName] = selectedList.toList();
        }
      } else {
        final textValue = dynamicControllers[filterName]?.text.trim();
        if (textValue != null && textValue.isNotEmpty) {
          value = textValue;
        }
      }

      if (value != null && value.isNotEmpty) {
        filterValues[filterName] = {
          "value": value,
          "display_value": value == filter.unit
              ? value
              : value +
                    (filter.unit != null && filter.unit!.isNotEmpty
                        ? " ${filter.unit}"
                        : ""),
          "unit": filter.unit,
          "label": filter.filterLabel ?? _formatKeyName(filterName),
          "type": filter.filterType ?? "text",
        };
      }
    }

    return filterValues;
  }

  String _formatKeyName(String key) {
    return key
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (word) => word.isNotEmpty
              ? word[0].toUpperCase() + word.substring(1).toLowerCase()
              : word,
        )
        .join(' ');
  }

  void navigate() {
    hideKeyboard();
    final List<ProductImage> productImages = pickedFilePathList.map((file) {
      return ProductImage(s3Url: file);
    }).toList();
    final Product p = Product(
      images: productImages,
      gstAmount: gstPriceController.text,
      merchantGstNumber:
          Get.find<CommonController>()
              .profileData
              .value
              .data
              ?.merchantProfile
              ?.gstinNumber ??
          '',
      stockYardAddress: selectedShippingAddressData.value?.fullAddress,
      addressId: selectedShippingAddressData.value?.id,
      warehouseType: selectedWareHouseType.value,
      mainCategoryName: selectedMainCategory.value,
      subCategoryName: selectedSubCategory.value,
      productSubCategoryName: selectedSubProduct.value,
      productName: productNameController.text,
      productVideo: selectedVideo.value?.path,
      categoryProductName: selectedProduct.value,
      brand: brandNameController.text,
      mainCategoryId: int.parse(selectedMainCategoryId.value ?? "0"),
      subCategoryId: int.parse(selectedSubCategoryId.value ?? "0"),
      categoryProductId: int.parse(selectedProductId.value ?? "0"),
      productSubCategoryId: int.parse(selectedSubProductId.value ?? "0"),

      price: priceController.text,
      productCode: productCodeController.text,
      totalAmount: amountController.text,
      productNote: noteController.text,
      gstPercentage: (selectedGST.value ?? "").replaceAll("%", ""),
      termsAndConditions: termsController.text,
      outOfStock: false,
      stockQty: int.parse(
        stockController.text.isEmpty ? "0" : stockController.text,
      ),
      filterValues: buildFilterValues2(),
    );
    Get.toNamed(
      Routes.PRODUCT_DETAILS,
      arguments: {"product": p, "isFromAdd": true, "isFromConnector": false},
    );
  }

  Future<void> createProduct() async {
    isLoading.value = true;
    Map<String, dynamic> fields = {};
    final imageList = pickedFilePathList;
    int index = 1;
    final List<MapEntry<String, String>> selectedFiles = [];
    for (final path in imageList) {
      if (path.contains('http')) {
        fields["image_$index"] = path;
      } else {
        selectedFiles.add(MapEntry("image_$index", path));
      }
      index++;
    }

    if ((selectedVideo.value?.path ?? "") != "" && (selectedVideo.value?.path ?? "") != "abc") {
      selectedFiles.add(MapEntry("video", selectedVideo.value!.path));
    }

    final Map<String, String> payload = {};
    dynamicControllers.forEach((key, controller) {
      if (controller.text.isNotEmpty) {
        payload[key] = controller.text;
      }
    });
    fields = {
      "main_category_id": selectedMainCategoryId.value,
      "sub_category_id": selectedSubCategoryId.value,
    };

    if (productNames.isNotEmpty && selectedProductId.value != null) {
      fields["category_product_id"] = selectedProductId.value;
    }
    if (subProductNames.isNotEmpty && selectedSubProductId.value != null) {
      fields["product_sub_category_id"] = selectedSubProductId.value;
    }

    fields.addAll({
      "price": priceController.text,
      "warehouse_type": selectedWareHouseType.value,
      "stock_yard_address": selectedSiteAddress.value?.fullAddress,
      "total_amount": amountController.text,
      "product_note": noteController.text,
      "gst_percentage": (selectedGST.value ?? "").replaceAll("%", ""),
      "terms_and_conditions": termsController.text,
      "stock_qty": isOutStock.value == true
          ? int.parse(stockController.text)
          : 0,
      "outofstock": !isOutStock.value,
      "brand": brandNameController.text,
      // "is_active": isEnabled.value,
      "is_featured": false,
      "sort_order": "1",
      "filter_values": jsonEncode(buildFilterValues()),
    });
    try {
      final addTeamResponse = await _service.createProduct(
        fields: fields,
        files: selectedFiles,
      );
      if (addTeamResponse.success == true) {
        // await controller.fetchProducts();
        isLoading.value = false;
        Get.to(
          () => SuccessScreen(
            title: "Success!",
            header: "Product added successfully!",
            onTap: () {
              // Get.back();
              // Get.back();
              // Get.back();
              Get.toNamed(Routes.MAIN);
            },
          ),
        );
      } else {
        isLoading.value = false;
        SnackBars.errorSnackBar(
          content: addTeamResponse.message ?? 'Something went wrong!!',
        );
      }
    } catch (e) {
      isLoading.value = false;
    }
  }

  /// Update existing product
  Future<void> updateProduct() async {
    isLoading.value = true;

    final Map<String, dynamic> fields = {};
    final List<MapEntry<String, String>> selectedFiles = [];

    // 🟦 Step 2: Rebuild fields properly
    for (int i = 0; i < imageSlots.length; i++) {
      final path = imageSlots[i];
      final key = "image_${i + 1}";

      if (path == null || path.trim().isEmpty) continue;

      if (path.contains('http')) {
        fields[key] = path;
      } else {
        selectedFiles.add(MapEntry(key, path));
      }
    }
    if ((selectedVideo.value?.path ?? "") != "abc") {
      selectedFiles.add(MapEntry("video", selectedVideo.value?.path ?? ""));
    }

    // 🟨 Step 4: Add product fields
    fields.addAll({
      "price": priceController.text,
      "gst_percentage": (selectedGST.value ?? "").replaceAll("%", ""),
      "terms_and_conditions": termsController.text,
      "stock_qty": isOutStock.value ? stockController.text : "0",
      "brand": brandNameController.text,
      // "is_active": isEnabled.value.toString(),
      "is_featured": "false",
      "sort_order": "1",
      "low_stock_threshold": "10",
      "filter_values": json.encode(buildFilterValues()),
      "total_amount": amountController.text,
      "product_note": noteController.text,
      "outofstock": !isOutStock.value,
      "outofstock_note": noteStockController.text,
      "warehouse_type": selectedWareHouseType.value,
      "stock_yard_address": stockYardAddressController.text,
    });

    try {
      final res = await _service.updateProduct(
        productId: product.id!,
        fields: fields,
        files: selectedFiles.isNotEmpty ? selectedFiles : null,
      );

      if (res.success) {
        onApiCall?.call();
        Get.back();
        Get.back();
      } else {
        SnackBars.errorSnackBar(
          content: res.message ?? 'Something went wrong!',
        );
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: 'Update failed: $e');
    } finally {
      isLoading.value = false;
    }
  }

  final Rx<File?> selectedVideo = Rx<File?>(null);
  VideoPlayerController? videoPlayerController;
  final RxBool isVideoPortrait = false.obs;

  Future<void> openVideoPickerBottomSheet(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Select Video Option", style: MyTexts.medium16),
                const Gap(20),
                ListTile(
                  leading: const Icon(Icons.videocam_rounded),
                  title: const Text("Record Video"),
                  onTap: () {
                    Get.back();
                    pickVideo(isRecord: true);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.video_library_rounded),
                  title: const Text("Upload from Gallery"),
                  onTap: () {
                    Get.back();
                    pickVideo(isRecord: false);
                  },
                ),
                const Gap(8),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> pickVideo({required bool isRecord}) async {
    final picker = ImagePicker();
    final XFile? picked = await picker.pickVideo(
      source: isRecord ? ImageSource.camera : ImageSource.gallery,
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
  }

  void _checkVideoOrientation() {
    if (videoPlayerController != null) {
      final size = videoPlayerController!.value.size;
      isVideoPortrait.value = size.height > size.width;
      log(
        'Video Size: ${size.width}x${size.height}, Is Portrait: ${isVideoPortrait.value}',
      );
    }
  }

  void removeVideo() {
    selectedVideo.value = null;
    try {
      videoPlayerController?.pause();
      videoPlayerController?.dispose();
    } catch (_) {}
    videoPlayerController = null;
  }

  void openVideoDialog(BuildContext context, String videoPath, bool isNetwork) {
    try {
      videoPlayerController?.pause();
    } catch (_) {}

    final playerController = isNetwork
        ? VideoPlayerController.network(videoPath)
        : VideoPlayerController.file(File(videoPath));

    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (_) {
        return WillPopScope(
          onWillPop: () async {
            try {
              await playerController.pause();
              await playerController.dispose();
            } catch (_) {}
            return true;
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
                                  Navigator.pop(context);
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
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 20,
                                  ),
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
}
*/
