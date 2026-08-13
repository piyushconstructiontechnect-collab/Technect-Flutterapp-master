import 'dart:convert';
import "dart:developer";

import 'package:construction_technect/app/core/apiManager/endpoints.dart';
import 'package:construction_technect/app/core/apiManager/manage_api.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/hierarchy_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/profile_model.dart'
    as connector;
import 'package:construction_technect/app/modules/MarketPlace/Connector/ProjectDetails/models/connector_Project_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/AddressModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/DashboardModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/ProfileModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/SerciveCategoryModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/category_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/category_product_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/dynamic_filter_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/main_category_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/merchant_profile_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/merchant_projects.model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/merchat_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/module_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/persona_profile_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/subcategory_model.dart';

class HomeService extends GetxService {
  final ApiManager _apiManager = ApiManager();
  final ManageApi _manageApi = Get.find<ManageApi>();

  Future<dynamic> createProject({
    required String brandName,
    required String stock,
    required String note,
    required String terms,
    required String price,
    required String gstPrice,
    required String amount,
    required List<String?> imageSlots,
    String? addressId,
    String? warehouseType,
    String? description,
    String? videoPath,
  }) async {
    final Map<String, dynamic> fields = {
      "name": brandName,
      "addressId": addressId,
      "warehouseType": warehouseType,
      "code": "SKY-RES-004",
      "area": "25000",
      "address": "Plot 12, Sector 21, Navi Mumbai, Maharashtra 400706",
      "numberOfFloors": 12,
      "projectType": "Residential",
      "status": "Planning",
      "description":
          description ?? "Premium 2 & 3 BHK residences with clubhouse and swimming pool.",
    };

    final List<MapEntry<String, String>> files = [];

    /// 🖼 Multiple Images
    for (int i = 0; i < imageSlots.length; i++) {
      if (imageSlots[i] != null && imageSlots[i]!.isNotEmpty) {
        files.add(MapEntry("files", imageSlots[i]!));
        // ⚠ If backend expects images[] change key
      }
    }

    /// 🎥 Video
    if (videoPath != null && videoPath.isNotEmpty) {
      files.add(MapEntry("files", videoPath));
    }

    final response = await _manageApi.postMultipart(
      url: APIConstants.projectAdd,
      fields: fields,
      files: files,
    );

    print("STATUS CODE: ${response.statusCode}");
    print("RESPONSE BODY: ${response.body}");

    return jsonDecode(response.body);
  }

  Future<dynamic> createInventoryProduct({
    required String inventoryType,
    required String categoryProductId,
    required String addressId,
    required String name,
    required String brand,
    required String description,
    required double price,
    required double gstPercentage,
    required double gstAmount,
    required double finalPrice,
    required int stock,
    required String warehouseDetails,
    String? note,
    String? termsAndConditions,
    required String uom,
    required String uoc,
    required String packageType,
    required String shape,
    required String texture,
    required String colour,
    required String size,
    String? finenessModules,
    double? specificGravity,
    double? bulkDensity,
    double? waterAbsorption,
    double? moistureContent,
    double? clayDustContent,
    double? siltContent,
    String? machineType,
    required List<String?> imageSlots,
    String? videoPath,
  }) async {
    final Map<String, dynamic> fields = {
      "inventoryType": inventoryType,
      "categoryProductId": categoryProductId,
      "addressId": addressId,
      "name": name,
      "brand": brand,
      "description": description,
      "price": price,
      "gstPercentage": gstPercentage,
      "gstAmount": gstAmount,
      "finalPrice": finalPrice,
      "stock": stock,
      "warehouseDetails": warehouseDetails,
      "note": note,
      "termsAndConditions": termsAndConditions,
      "uom": uom,
      "uoc": uoc,
      "packageType": packageType,
      "shape": shape,
      "texture": texture,
      "colour": colour,
      "size": size,
      "finenessModules": finenessModules,
      if (specificGravity != null) "specificGravity": specificGravity,
      if (bulkDensity != null) "bulkDensity": bulkDensity,
      if (waterAbsorption != null) "waterAbsorption": waterAbsorption,
      if (moistureContent != null) "moistureContent": moistureContent,
      if (clayDustContent != null) "clayDustContent": clayDustContent,
      if (siltContent != null) "siltContent": siltContent,
      "machineType": machineType,
    };

    // Replace null or empty string fields with "N/A" for string values
    // to satisfy backend validation, as requested by the user.
    fields.forEach((key, value) {
      if (value == null || (value is String && value.trim().isEmpty)) {
        // We only set "N/A" for fields that the backend expects as strings.
        // For numeric fields (doubles/ints), we keep them as is or they are required.
        final stringFields = [
          "warehouseDetails",
          "note",
          "termsAndConditions",
          "uom",
          "uoc",
          "packageType",
          "shape",
          "texture",
          "colour",
          "size",
          "machineType",
          "brand",
          "description",
          "finenessModules",
        ];
        if (stringFields.contains(key)) {
          fields[key] = "N/A";
        }
      }
    });

    // Clean up remaining null fields (like optional doubles that are still null)
    fields.removeWhere((key, value) => value == null);

    final List<MapEntry<String, String>> files = [];

    for (int i = 0; i < imageSlots.length; i++) {
      if (imageSlots[i] != null && imageSlots[i]!.isNotEmpty) {
        files.add(MapEntry("files", imageSlots[i]!));
      }
    }

    final response = await _manageApi.postMultipart(
      url: APIConstants.merchantInventoryProductCreate,
      fields: fields,
      files: [
        ...files,
        if (videoPath != null && videoPath.isNotEmpty) MapEntry("files", videoPath),
      ],
    );

    return response;
  }

  Future<dynamic> updateInventoryProduct({
    required String productId,
    required String inventoryType,
    required String categoryProductId,
    required String addressId,
    required String name,
    required String brand,
    required String description,
    required double price,
    required double gstPercentage,
    required double gstAmount,
    required double finalPrice,
    required int stock,
    required String warehouseDetails,
    String? note,
    String? termsAndConditions,
    required String uom,
    required String uoc,
    required String packageType,
    required String shape,
    required String texture,
    required String colour,
    required String size,
    String? finenessModules,
    double? specificGravity,
    double? bulkDensity,
    double? waterAbsorption,
    double? moistureContent,
    double? clayDustContent,
    double? siltContent,
    String? machineType,
    required List<String?> imageSlots,
    String? videoPath,
  }) async {
    final Map<String, dynamic> fields = {
      "inventoryType": inventoryType,
      "categoryProductId": categoryProductId,
      "addressId": addressId,
      "name": name,
      "brand": brand,
      "description": description,
      "price": price,
      "gstPercentage": gstPercentage,
      "gstAmount": gstAmount,
      "finalPrice": finalPrice,
      "stock": stock,
      "warehouseDetails": warehouseDetails,
      "note": note,
      "termsAndConditions": termsAndConditions,
      "uom": uom,
      "uoc": uoc,
      "packageType": packageType,
      "shape": shape,
      "texture": texture,
      "colour": colour,
      "size": size,
      "finenessModules": finenessModules,
      "machineType": machineType,
      if (specificGravity != null) "specificGravity": specificGravity,
      if (bulkDensity != null) "bulkDensity": bulkDensity,
      if (waterAbsorption != null) "waterAbsorption": waterAbsorption,
      if (moistureContent != null) "moistureContent": moistureContent,
      if (clayDustContent != null) "clayDustContent": clayDustContent,
      if (siltContent != null) "siltContent": siltContent,
    };

    // Add removal flags (Removed as per API requirement: remove_image_X should not exist)
    // fields.addAll(removedImages);

    // Clean up empty fields: set strings to "N/A" if empty, remove nulls
    fields.forEach((key, value) {
      if (value == null || (value is String && value.trim().isEmpty)) {
        final stringFields = [
          "warehouseDetails",
          "note",
          "termsAndConditions",
          "uom",
          "uoc",
          "packageType",
          "shape",
          "texture",
          "colour",
          "size",
          "machineType",
          "brand",
          "description",
          "finenessModules",
        ];
        if (stringFields.contains(key)) {
          fields[key] = "N/A";
        }
      }
    });
    fields.removeWhere((key, value) => value == null);

    final List<MapEntry<String, String>> files = [];

    // 1. New Local Files
    for (int i = 0; i < imageSlots.length; i++) {
      final path = imageSlots[i];
      if (path == null || path.isEmpty) continue;

      if (!path.startsWith('http')) {
        files.add(MapEntry("files", path));
      }
    }

    final response = await _manageApi.patchMultipart(
      url: "${APIConstants.merchantInventoryProductCreate}/$productId",
      fields: fields,
      files: [
        ...files,
        if (videoPath != null && videoPath.isNotEmpty) MapEntry("files", videoPath),
      ],
    );

    return response;
  }

  Future<dynamic> createInventoryGeneric({
    required String inventoryType,
    required String categoryProductId,
    required String addressId,
    required String name,
    required String brand,
    required String description,
    required double price,
    required double gstPercentage,
    required double gstAmount,
    required double finalPrice,
    required int stock,
    required String unit,
    String? note,
    String? termsAndConditions,
    String? uoc,
    String? referenceUrl,
    Map<String, dynamic>? features,
    required List<String?> imageSlots,
  }) async {
    final Map<String, dynamic> fields = {
      "inventoryType": inventoryType,
      "categoryProductId": categoryProductId,
      "addressId": addressId,
      "name": name,
      "brand": brand,
      "description": description,
      "price": price,
      "gstPercentage": gstPercentage,
      "gstAmount": gstAmount,
      "finalPrice": finalPrice,
      "stock": stock,
      "unit": unit,
      "note": note,
      // "termsAndConditions": termsAndConditions,
      // "uoc": uoc,
      "referenceUrl": referenceUrl,
      if (features != null) "features": jsonEncode(features),
    };

    // Clean up empty fields: set strings to "N/A" if empty, remove nulls
    fields.forEach((key, value) {
      if (value == null || (value is String && value.trim().isEmpty)) {
        final stringFields = [
          "note",
          "termsAndConditions",
          "uoc",
          "referenceUrl",
          "brand",
          "description",
        ];
        if (stringFields.contains(key)) {
          fields[key] = "N/A";
        }
      }
    });
    fields.removeWhere((key, value) => value == null);

    final List<MapEntry<String, String>> files = [];

    for (int i = 0; i < imageSlots.length; i++) {
      if (imageSlots[i] != null && imageSlots[i]!.isNotEmpty) {
        files.add(MapEntry("files", imageSlots[i]!));
      }
    }

    final response = await _manageApi.postMultipart(
      url: APIConstants.merchantInventoryGeneric,
      fields: fields,
      files: files,
    );

    return response;
  }

  Future<dynamic> updateInventoryGeneric({
    required String productId,
    required String inventoryType,
    required String categoryProductId,
    required String addressId,
    required String name,
    required String brand,
    required String description,
    required double price,
    required double gstPercentage,
    required double gstAmount,
    required double finalPrice,
    required int stock,
    required String unit,
    String? note,
    String? termsAndConditions,
    String? uoc,
    String? referenceUrl,
    Map<String, dynamic>? features,
    required List<String?> imageSlots,
    // required Map<String, String> removedImages,
  }) async {
    final Map<String, dynamic> fields = {
      "inventoryType": inventoryType,
      "categoryProductId": categoryProductId,
      "addressId": addressId,
      "name": name,
      "brand": brand,
      "description": description,
      "price": price,
      "gstPercentage": gstPercentage,
      "gstAmount": gstAmount,
      "finalPrice": finalPrice,
      "stock": stock,
      "unit": unit,
      "note": note,
      // "termsAndConditions": termsAndConditions,
      // "uoc": uoc,
      "referenceUrl": referenceUrl,
      if (features != null) "features": jsonEncode(features),
    };

    // fields.addAll(removedImages); // Removed as per API requirement

    // Clean up empty fields: set strings to "N/A" if empty, remove nulls
    fields.forEach((key, value) {
      if (value == null || (value is String && value.trim().isEmpty)) {
        final stringFields = [
          "note",
          "termsAndConditions",
          "uoc",
          "referenceUrl",
          "brand",
          "description",
        ];
        if (stringFields.contains(key)) {
          fields[key] = "N/A";
        }
      }
    });
    fields.removeWhere((key, value) => value == null);

    final List<MapEntry<String, String>> files = [];

    // 1. New Local Files
    for (int i = 0; i < imageSlots.length; i++) {
      final path = imageSlots[i];
      if (path == null || path.isEmpty) continue;

      if (!path.startsWith('http')) {
        files.add(MapEntry("files", path));
      }
    }

    final response = await _manageApi.patchMultipart(
      url: "${APIConstants.merchantInventoryGeneric}/$productId",
      fields: fields,
      files: files,
    );

    return response;
  }

  Future<MainCategoryModel> getMainCategories({required String moduleID}) async {
    try {
      final response = await _manageApi.get(
        url: '${Endpoints.mainCatApi}$moduleID&includeInactive=false',
      );
      return MainCategoryModel.fromJson(response);
    } catch (e, st) {
      throw Exception('Error in getting Main Categories: $e , $st');
    }
  }

  Future<FullCategoryModel> getCategories({required String mainCatID}) async {
    try {
      final response = await _manageApi.get(
        url: '${Endpoints.catApi}$mainCatID&includeInactive=false',
      );
      return FullCategoryModel.fromJson(response);
    } catch (e, st) {
      throw Exception('Error in getting Main Categories: $e , $st');
    }
  }

  Future<FullSubCategoryModel> getSubCategories({required String catID}) async {
    try {
      final response = await _manageApi.get(
        url: '${Endpoints.subCatApi}$catID&includeInactive=false',
      );
      return FullSubCategoryModel.fromJson(response);
    } catch (e, st) {
      throw Exception('Error in getting Sub Categories: $e , $st');
    }
  }

  Future<CategoryProductModel> getCategoriesProduct({
    required String subCatID,
    String? sort,
    double? radius,
  }) async {
    try {
      String url = '${Endpoints.catProdApi}$subCatID&includeInactive=true';
      if (sort != null) url += '&sort=$sort';
      if (radius != null) url += '&radius=$radius';

      final response = await _manageApi.get(url: url);
      return CategoryProductModel.fromJson(response);
    } catch (e, st) {
      throw Exception('Error in getting Categories Product: $e , $st');
    }
  }

  Future<DynamicFilterModel> getDynamicFilters({required String categoryProductId}) async {
    try {
      final response = await _manageApi.get(
        url: '${Endpoints.dynamicFilterApi}$categoryProductId&includeInactive=true',
      );
      return DynamicFilterModel.fromJson(response);
    } catch (e, st) {
      throw Exception('Error in getting Dynamic Filters: $e , $st');
    }
  }

  Future<CategoryProductModel> getCategoryProductDetails(String id) async {
    try {
      final response = await _manageApi.get(url: '/v1/api/business/category-products/$id');
      return CategoryProductModel.fromJson(response);
    } catch (e, st) {
      throw Exception('Error in getting Category Product Details: $e , $st');
    }
  }

  Future<ModuleModel> getAllModules({required String mFor}) async {
    try {
      final response = await _manageApi.get(
        url: '${Endpoints.moduleApi}$mFor&includeInactive=false',
      );
      return ModuleModel.fromJson(response);
    } catch (e, st) {
      throw Exception('Error in getting Modules: $e , $st');
    }
  }

  Future<ProjectResponse> getMerchantProjects() async {
    try {
      final response = await _manageApi.get(url: Endpoints.merchantProjects);
      return ProjectResponse.fromJson(response);
    } catch (e, st) {
      throw Exception('Error in getting Merchant Projects: $e , $st');
    }
  }

  // Future<ProjectListModel> getProjectsByType({required String projectType, int page = 1}) async {
  //   try {
  //     final response = await _manageApi.get(
  //       url: '${Endpoints.projectsApi}?projectType=$projectType&page=$page&limit=20',
  //     );
  //     return ProjectListModel.fromJson(response);
  //   } catch (e, st) {
  //     throw Exception('Error in getting Projects by Type: $e , $st');
  //   }
  // }

  Future<ProjectListModel> getMarketplaceProjects({
    required ProjectFilter filter,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParams = filter.toQueryParams();
      queryParams['page'] = page.toString();
      queryParams['limit'] = limit.toString();

      // Trim all keys and values to avoid accidental spaces leading to '+'
      final trimmedParams = queryParams.map((key, value) => MapEntry(key.trim(), value.trim()));

      final uri = Uri.parse(Endpoints.projectsApi).replace(queryParameters: trimmedParams);
      log("🌐 Marketplace Projects URL: $uri");

      final response = await _manageApi.get(url: uri.toString());
      return ProjectListModel.fromJson(response);
    } catch (e, st) {
      throw Exception('Error in getting Marketplace Projects: $e , $st');
    }
  }

  Future<ConnectorProject?> getProjectDetail(String id) async {
    try {
      final response = await _manageApi.get(url: '${Endpoints.projectsApi}/$id');
      if (response != null && response['success'] == true) {
        final projectData = response['data'] ?? response['project'];
        if (projectData != null) {
          return ConnectorProject.fromJson(projectData);
        }
      }
      return null;
    } catch (e, st) {
      log('Error in getting Project Detail: $e , $st');
      return null;
    }
  }

  Future<dynamic> recordReferralShare(String shareType) async {
    try {
      final response = await _apiManager.postObject(
        url: "/v1/api/business/referral/share",
        body: {"shareType": shareType},
      );
      return response;
    } catch (e) {
      log('Error recording referral share: $e');
      rethrow;
    }
  }

  Future<ProfileModel> getProfile() async {
    try {
      final response = await _apiManager.get(
        url: myPref.isTeamLogin.val == true ? APIConstants.teamProfile : APIConstants.profile,
      );

      return ProfileModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<connector.ProfileModel> getProfileM() async {
    try {
      final response = await _apiManager.get(
        url: myPref.isTeamLogin.val == true ? APIConstants.teamProfile : APIConstants.profile,
      );
      return connector.ProfileModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<PersonaProfileModel> getPersona() async {
    try {
      final response = await _manageApi.get(url: Endpoints.personaApi);
      return PersonaProfileModel.fromJson(response);
    } catch (e, st) {
      throw Exception('Error in getting Persona: $e , $st');
    }
  }

  Future<MerchantProfileModel> getMerchantProfile(
    String profileID, {
    bool forceRefresh = false,
  }) async {
    try {
      final cachedData = myPref.getMerchantProfileData();
      if (cachedData != null && cachedData.isNotEmpty && !forceRefresh) {
        log("📦 Loaded MerchantProfile from cache");

        // Asynchronously fetch fresh data in background so next time we have newer
        _manageApi
            .get(url: Endpoints.merchantProfileApi)
            .then((response) {
              myPref.setMerchantProfileData(response);
            })
            .catchError((e) {
              log("Background MerchantProfile fetch failed: $e");
            });

        return MerchantProfileModel.fromJson(cachedData);
      }

      log("🌐 Calling API merchantProfileApi");
      final response = await _manageApi.get(url: Endpoints.merchantProfileApi);
      myPref.setMerchantProfileData(response);
      return MerchantProfileModel.fromJson(response);
    } catch (e, st) {
      throw Exception('Error in getting Merchant Profile: $e , $st');
    }
  }

  Future<AddressModel> getAddress() async {
    try {
      final response = await _apiManager.get(url: APIConstants.address);

      return AddressModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<DashboardModel> getDashboard() async {
    try {
      final response = await _apiManager.get(url: APIConstants.merchantDashboard);
      return DashboardModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<AllMerchantStoreModel> getMerchantStore() async {
    try {
      final response = await _apiManager.get(url: APIConstants.connectorMerchantStore);
      return AllMerchantStoreModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<CatalogResponse>? _hierarchyFuture;

  Future<CatalogResponse> getCategoryHierarchy({bool forceRefresh = false}) async {
    // 1. Return pending request if exists
    if (_hierarchyFuture != null && !forceRefresh) return _hierarchyFuture!;

    // 2. Check Cache
    if (!forceRefresh) {
      final cached = myPref.fetchHierarchyModel();
      if (cached != null) return cached;
    }

    // 3. Trigger API (Only one at a time)
    _hierarchyFuture = _performHierarchyFetch();
    return _hierarchyFuture!;
  }

  Future<CatalogResponse> _performHierarchyFetch() async {
    try {
      log("🌐 Syncing Hierarchy from API...");
      final response = await _apiManager.get(
        url: '/v1/api/marketplace/hierarchy',
        isAuthenticated: false,
      );
      final CatalogResponse data = CatalogResponse.fromJson(response);

      // Save to cache
      myPref.saveHierarchyModel(data);
      return data;
    } catch (e) {
      log("❌ Failed to sync Hierarchy: $e");
      _hierarchyFuture = null; // Reset on failure so we can try again
      rethrow;
    }
  }

  Future<ServiceCategoryModel> getCategoryServiceHierarchy() async {
    try {
      final response = await _apiManager.get(url: '/v1/api/business/service-categories/hierarchy');
      return ServiceCategoryModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> updateBusinessHours(String profileID, Map<String, dynamic> bizHours) async {
    try {
      final json = {"businessHours": bizHours};
      log('$json');
      final response = await _manageApi.patch(url: Endpoints.bizHoursApi, body: json);
      if (response["success"] == true) {
        return true;
      } else {
        return false;
      }
    } catch (e, st) {
      throw Exception('Error in updating Business Hours: $e , $st');
    }
  }

  Future<bool> updateUserInfo({
    required String businessEmail,
    required String businessPhone,
    required String alternateBusinessPhone,
  }) async {
    try {
      final json = {
        "businessEmail": businessEmail,
        "businessPhone": businessPhone,
        "alternateBusinessPhone": alternateBusinessPhone,
      };
      final response = await _manageApi.patch(url: Endpoints.userInfoApi, body: json);
      if (response["success"] == true) {
        return true;
      } else {
        return false;
      }
    } catch (e, st) {
      throw Exception('Error in updating User Info: $e , $st');
    }
  }

  Future<dynamic> updatePOCDetails({
    required String profileID,
    required String pocName,
    required String pocDesignation,
    required String pocPhone,
    required String pocAlternatePhone,
    required String pocEmail,
  }) async {
    try {
      final json = <String, dynamic>{
        "pocName": pocName,
        "pocDesignation": pocDesignation,
        "pocPhone": pocPhone,
        if (pocAlternatePhone.trim().isNotEmpty) "pocAlternatePhone": pocAlternatePhone.trim(),
        "pocEmail": pocEmail,
      };
      final response = await _manageApi.patch(url: Endpoints.pocApi, body: json);
      log("Response from POC update: $response");
      return response;
    } catch (e, st) {
      log('Error in updating POC Details: $e , $st');
      return null;
    }
  }

  Future<dynamic> updateCertificates({
    required String fileName,
    required String title,
    required String profileID,
  }) async {
    try {
      final fileJson = [MapEntry("file", fileName)];
      final json = {"title": title};
      final response = await _manageApi.postMultipart(
        url: Endpoints.certApi,
        fields: json,
        files: fileJson,
      );
      return response;
    } catch (e, st) {
      log('Error in updating Uploading Certificates: $st');
      return null;
    }
  }

  Future<dynamic> updateBizMetrics({
    required String profileID,
    required String bizName,
    required String bizType,
    required String bizEmail,
    required String bizPhone,
    String? businessWebsite,
    String? alternateBizPhone,
    required String yearOfEstablish,
    required String fileName,
    String? gstin,
  }) async {
    try {
      final fileJson = [MapEntry("file", fileName)];
      final json = <String, String>{
        "businessName": bizName,
        "businessType": bizType.toLowerCase(),
        "businessEmail": bizEmail,
        "businessPhone": bizPhone,
        "yearOfEstablish": yearOfEstablish,
        if ((businessWebsite ?? "").isNotEmpty) "businessWebsite": businessWebsite!,
        if ((alternateBizPhone ?? "").isNotEmpty) "alternateBusinessPhone": alternateBizPhone!,
      };
      final response = await _manageApi.patchMultipart(
        url: Endpoints.bizDetailsApi,
        fields: json,
        files: fileJson,
      );
      log("Response from merchant profile: $response");
      return response;
    } catch (e, st) {
      log('Error in updating User Info: $e , $st');
      return null;
    }
  }

  Future<bool> deleteCertificate({
    required String profileType,
    required String profileID,
    required String certKey,
  }) async {
    try {
      final json = {"profileType": profileType, "profileId": profileID, "certificateKey": certKey};
      final response = await _manageApi.deleteObject(url: Endpoints.delCertAPi, body: json);
      if (response["success"] == true) {
        return true;
      } else {
        return false;
      }
    } catch (e, st) {
      throw Exception('Error in deleting: $e , $st');
    }
  }

  Future<dynamic> requestConnection(String targetProfileId) async {
    try {
      final response = await _manageApi.postObject(
        url: '/v1/api/marketplace/connection/request',
        body: {"targetProfileId": targetProfileId},
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }
}
