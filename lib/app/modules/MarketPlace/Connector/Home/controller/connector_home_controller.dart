import 'dart:developer';

import 'package:construction_technect/app/core/services/app_service.dart';
import 'package:construction_technect/app/core/utils/imports.dart' hide Category, SubCategory;
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/hierarchy_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/services/connector_home_service.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/SerciveCategoryModel.dart';
import 'package:geolocator/geolocator.dart';

class ConnectorHomeController extends GetxController {
  final ConnectorHomeService connectorHomeService = Get.find<ConnectorHomeService>();
  final AppHiveService _appHiveService = Get.find<AppHiveService>();

  final isLoading = false.obs;

  Rxn<CatalogResponse> categoryHierarchyData = Rxn<CatalogResponse>();
  Rxn<CatalogResponse> catalogResponse = Rxn<CatalogResponse>();
  Rx<ServiceCategoryModel> categoryHierarchyDataCM = ServiceCategoryModel().obs;
  Rxn<CatalogResponse> categoryHierarchyData2 = Rxn<CatalogResponse>();
  RxBool isGridView = true.obs;
  RxInt selectedIndex = 0.obs;

  //Connector
  RxList<Module> connectorModuleData = <Module>[].obs;
  // Rx<Module?> connectorModuleData = Rx<Module?>(null);  // Rx<MainCategoryResponse> mainCategoryData = MainCategoryResponse().obs;
  RxList<SubModule> mainCategories = <SubModule>[].obs;
  RxMap<String, List<Category>> categoryMap = <String, List<Category>>{}.obs;
  final RxMap<String, List<SubCategory>> subCategoryMap = <String, List<SubCategory>>{}.obs;

  RxInt marketPlace = 0.obs;

  @override
  void onInit() {
    super.onInit();
    // fetchCatalogHierarchy();
    // fetchCategoryHierarchy();
    // fetchCategoryServiceHierarchy();
    if (myPref.getToken().isNotEmpty) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (myPref.role.val == "connector" || myPref.role.val == "partner") {
          // fetchConnectorModule();
          getConnectorModuleData();
        }
      });
    }
  }

  @override
  void onReady() {
    super.onReady();
    fetchCatalogHierarchy();
    WidgetsBinding.instance.addPostFrameCallback((val) async {
      await fetchCurrentLocation();
    });
  }

  //Connector
  Future<void> getConnectorModuleData() async {
    try {
      isLoading.value = true;
      final apiData = await _ensureHierarchyData();

      if (apiData != null) {
        final modules = _getConnectorModules(apiData);
        connectorModuleData.value = modules;
        log("✅ Loaded connector modules (${modules.length}) from cache/API");
        _afterModuleLoaded();
      }
    } catch (e) {
      log("❌ Error in getConnectorModuleData: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<CatalogResponse?> _ensureHierarchyData() async {
    // 1. Try Memory first
    if (catalogResponse.value != null && catalogResponse.value!.data != null) {
      return catalogResponse.value;
    }

    // 2. Try Hive Cache
    final cached = myPref.fetchHierarchyModel();
    if (cached != null) {
      log("📦 Hierarchy data loaded from CACHE");
      catalogResponse.value = cached;
      return cached;
    }

    // 3. Fallback to API
    log("🌐 Calling API for catalog hierarchy as CACHE is EMPTY...");
    try {
      final apiData = await connectorHomeService.getCatalogHierarchy();
      myPref.saveHierarchyModel(apiData);
      catalogResponse.value = apiData;
      return apiData;
    } catch (e) {
      log("❌ API Hierarchy Fetch failed: $e");
      return null;
    }
  }

  List<Module> _getConnectorModules(CatalogResponse response) {
    return response.data?.where((m) => m.moduleFor == "connector").toList() ?? [];
  }

  Future<void> _afterModuleLoaded() async {
    final modules = connectorModuleData;

    if (modules.isEmpty) {
      log("❌ No connector modules found");
      return;
    }

    final firstModule = modules.first;

    log("🚀 Using module: ${firstModule.id}");

    await fetchMainCategoryFromCatalog(firstModule);
  }

  // Future<void> fetchConnectorModule() async {
  //   try {
  //     isLoading(true);
  //     // Load cached data first
  //     // final cachedCategoryHierarchy = myPref.getCategoryHierarchyModel();
  //     // if (cachedCategoryHierarchy != null) {
  //     //   categoryHierarchyData.value = cachedCategoryHierarchy;
  //     // }
  //     //
  //     // // Fetch fresh data from API
  //     final apiConnectorModule = await connectorHomeService.getConnectorModule();
  //     connectorModuleData.value = apiConnectorModule;
  //     Future.delayed(Duration(microseconds: 100),()async{
  //       await fetchMainCategory(connectorModuleData.value.data!.modules?[0].id);
  //     });
  //     // Store in local storage
  //     // myPref.setCategoryHierarchyModel(apiConnectorModule);
  //   } catch (e) {
  //     // Fallback to cached data if API fails
  //     // final cachedCategoryHierarchy = myPref.getCategoryHierarchyModel();
  //     // if (cachedCategoryHierarchy != null) {
  //     //   categoryHierarchyData.value = cachedCategoryHierarchy;
  //     // }
  //     log('Error fetching category hierarchy: $e');
  //   } finally {
  //     isLoading(false);
  //   }
  // }
  Future<void> fetchMainCategoryFromCatalog(Module module) async {
    try {
      isLoading.value = true;

      mainCategories.clear();

      final subModules = module.subModules ?? [];

      if (subModules.isEmpty) {
        log("❌ No subModules found");
        return;
      }

      mainCategories.assignAll(subModules);

      log("✅ Loaded MainCategories: ${subModules.length}");

      await _fetchSubCategoriesForAll();
    } catch (e) {
      log("❌ Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchSubCategoriesForAll() async {
    for (final mainCat in mainCategories) {
      if (mainCat.id != null) {
        await fetchCategoriesByMainId(mainCat.id);
      }
    }

    log("🚀 All categories loaded from catalog");
  }

  Module? getModuleById(String? id) {
    try {
      return catalogResponse.value?.data?.firstWhereOrNull((m) => m.id == id);
    } catch (e) {
      return null;
    }
  }
  // Future<void> fetchMainCategory(String? moduleId) async {
  //   try {
  //     isLoading(true);
  //     mainCategories.clear();
  //     final response = await connectorHomeService.getMainCategory(moduleId);
  //     final result = response.data;
  //     mainCategories.value = result ?? [];
  //     for (final mainCat in mainCategories) {
  //       if (mainCat.id != null) {
  //         Future.delayed(const Duration(microseconds: 100),() async {
  //           await fetchCategoriesByMainId(mainCat.id);
  //         });
  //       }
  //     }
  //   } catch (e) {
  //     log('Error fetching category hierarchy: $e');
  //   } finally {
  //     isLoading(false);
  //   }
  //   return;
  // }

  Future<void> fetchCategoriesByMainId(String? mainCategoryId) async {
    try {
      final key = mainCategoryId ?? "";

      if (key.isEmpty) {
        log("❌ Invalid mainCategoryId");
        return;
      }

      // =========================
      // 1. FIND FROM mainCategories (SubModule)
      // =========================
      final subModule = mainCategories.firstWhere((m) => m.id == key, orElse: () => SubModule());

      final categories = subModule.categories ?? [];

      if (categories.isEmpty) {
        log("❌ No categories found for $key");
        return;
      }

      // =========================
      // 2. STORE IN MAP
      // =========================
      categoryMap[key] = categories;

      log("✅ Categories loaded from Catalog for $key (${categories.length})");
    } catch (e) {
      log("❌ Error fetching category: $e");
    }
  }

  Future<void> fetchSubCategoriesByCategoryId(String? categoryId) async {
    final response = await connectorHomeService.getSubCategory(categoryId);
    final result = response.data;
    subCategoryMap[categoryId ?? ""] = result;
  }

  Future<void> fetchCatalogHierarchy() async {
    try {
      isLoading.value = true;
      await _ensureHierarchyData();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchCategoryHierarchy() async {
    try {
      isLoading.value = true;
      // Load cached data first
      final cachedCategoryHierarchy = myPref.fetchHierarchyModel();
      if (cachedCategoryHierarchy != null) {
        categoryHierarchyData.value = cachedCategoryHierarchy;
        return;
      }

      // Fetch fresh data from API
      final apiCategoryHierarchy = await connectorHomeService.getCategoryHierarchy();
      categoryHierarchyData.value = apiCategoryHierarchy;

      // Store in local storage
      myPref.saveHierarchyModel(apiCategoryHierarchy);
    } catch (e) {
      // Fallback to cached data if API fails
      final cachedCategoryHierarchy = myPref.fetchHierarchyModel();
      if (cachedCategoryHierarchy != null) {
        categoryHierarchyData.value = cachedCategoryHierarchy;
      }
      log('Error fetching category hierarchy: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchCategoryServiceHierarchy() async {
    try {
      isLoading.value = true;
      // Load cached data first
      final cachedCategoryHierarchy = myPref.getServiceCategoryHierarchyModel();
      if (cachedCategoryHierarchy != null) {
        categoryHierarchyDataCM.value = cachedCategoryHierarchy;
      }

      // Fetch fresh data from API
      final apiCategoryHierarchy = await connectorHomeService.getCategoryServiceHierarchy();
      categoryHierarchyDataCM.value = apiCategoryHierarchy;

      // Store in local storage
      myPref.setServiceCategoryHierarchyModel(apiCategoryHierarchy);
    } catch (e) {
      // Fallback to cached data if API fails
      final cachedCategoryHierarchy = myPref.getServiceCategoryHierarchyModel();
      if (cachedCategoryHierarchy != null) {
        categoryHierarchyDataCM.value = cachedCategoryHierarchy;
      }
      log('Error fetching category hierarchy: $e');
    } finally {
      isLoading.value = false;
    }
  }

  RxDouble currentLatitude = 0.0.obs;
  RxDouble currentLongitude = 0.0.obs;
  final RxBool isLocationDialogShowing = false.obs;

  Future<void> fetchCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        if (!isLocationDialogShowing.value) {
          _showMandatoryLocationDialog();
        }
        return;
      }

      if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
        final Position position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
        );

        currentLatitude.value = position.latitude;
        currentLongitude.value = position.longitude;
        return;
      }

      if (permission == LocationPermission.unableToDetermine ||
          permission == LocationPermission.denied) {
        _showMandatoryLocationDialog();
      }
    } catch (e) {
      log('Error fetching location: $e');
    }
  }

  void _showMandatoryLocationDialog() {
    isLocationDialogShowing.value = true;

    Get.dialog(
      PopScope(
        canPop: false,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Colors.white,
          titlePadding: const EdgeInsets.all(20),
          contentPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
          title: Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFF9D0CB)),
              color: const Color(0xFFFCECE9),
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Center(
              child: Text(
                'Enable Location',
                style: MyTexts.medium15.copyWith(color: MyColors.gray2E),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          content: Text(
            'Location permission is required to continue. Please enable location access in settings.',
            style: MyTexts.medium14.copyWith(color: MyColors.gray54),
            textAlign: TextAlign.center,
          ),
          actions: [
            RoundedButton(
              onTap: () async {
                try {
                  final openedApp = await Geolocator.openAppSettings();
                  if (!openedApp) {
                    await Geolocator.openLocationSettings();
                  }
                } catch (e) {
                  log('Error opening settings: $e');
                }
                const int maxAttempts = 6;
                const Duration interval = Duration(seconds: 1);

                for (int attempt = 0; attempt < maxAttempts; attempt++) {
                  await Future.delayed(interval);
                  final LocationPermission after = await Geolocator.checkPermission();

                  if (after == LocationPermission.always ||
                      after == LocationPermission.whileInUse) {
                    if (Get.isDialogOpen ?? false) Get.back();
                    isLocationDialogShowing.value = false;
                    await fetchCurrentLocation();
                    return;
                  }

                  if (after == LocationPermission.denied) {
                    final requested = await Geolocator.requestPermission();
                    if (requested == LocationPermission.always ||
                        requested == LocationPermission.whileInUse) {
                      if (Get.isDialogOpen ?? false) Get.back();
                      isLocationDialogShowing.value = false;
                      await fetchCurrentLocation();
                      return;
                    }
                  }
                }
                if (Get.isDialogOpen ?? false) Get.back();
                isLocationDialogShowing.value = false;
                Future.delayed(const Duration(milliseconds: 200), () {
                  if (!isLocationDialogShowing.value) _showMandatoryLocationDialog();
                });
              },
              buttonName: 'Continue',
              borderRadius: 12,
              verticalPadding: 0,
              height: 45,
              color: const Color(0xFFE53D26),
            ),
          ],
        ),
      ),
      barrierDismissible: false,
    ).then((_) {
      isLocationDialogShowing.value = false;
    });
  }

  final features = [
    {"title": "Marketplace", "icon": Asset.role1, "available": true},
    {"title": "CRM", "icon": Asset.crm, "available": false},
    {"title": "ERP", "icon": Asset.erp, "available": false},
    {"title": "Project Management", "icon": Asset.project, "available": false},
    {"title": "HRMS", "icon": Asset.hrms, "available": false},
    {"title": "Portfolio Management", "icon": Asset.portfolio, "available": false},
    {"title": "OVP", "icon": Asset.ovp, "available": false},
    {"title": "Construction Taxi", "icon": Asset.taxi, "available": false},
  ];



  @override
  void onClose() {
    // TODO: implement onClose
    super.onClose();
  }
}
