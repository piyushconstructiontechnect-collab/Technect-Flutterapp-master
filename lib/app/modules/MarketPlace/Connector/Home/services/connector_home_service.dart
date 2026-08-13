import 'dart:convert';

import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/category_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/connector_product_detail_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/marketplace_products_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/profile_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/sub_category_item_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/sub_category_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ProjectDetails/models/connector_Project_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/AddressModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/DashboardModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/SerciveCategoryModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/main_category_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/merchat_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/services/HomeService.dart';

class ConnectorHomeService extends GetxService {
  final ApiManager _apiManager = ApiManager();

  Future<dynamic> createProject({
    required Map<String, dynamic> fields,
    required List<MapEntry<String, String>> files,
  }) async {
    return await _apiManager.postMultipart(
      url: APIConstants.projectAdd,
      fields: fields,
      files: files,
    );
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

  Future<ProjectListModel> getProjects() async {
    try {
      final response = await _apiManager.get(url: APIConstants.projectGet);
      return ProjectListModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<ConnectorProject> getProjectById(String projectId) async {
    try {
      final response = await _apiManager.get(url: '${APIConstants.projectGet}/$projectId');
      return ConnectorProject.fromJson(response['data'] ?? response);
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> updateProject({
    required String projectId,
    required Map<String, dynamic> fields,
    List<MapEntry<String, String>>? files,
  }) async {
    return await _apiManager.patchMultipart(
      url: '${APIConstants.projectGet}/$projectId',
      fields: fields,
      files: files,
    );
  }

  Future<dynamic> deleteProject(String projectId) async {
    try {
      return await _apiManager.delete(url: '${APIConstants.projectGet}/$projectId');
    } catch (e) {
      rethrow;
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

  Future<CatalogResponse> getCategoryHierarchy({bool forceRefresh = false}) async {
    return await Get.find<HomeService>().getCategoryHierarchy(forceRefresh: forceRefresh);
  }

  Future<CatalogResponse> getCatalogHierarchy({bool forceRefresh = false}) async {
    return await Get.find<HomeService>().getCategoryHierarchy(forceRefresh: forceRefresh);
  }
  //Connector

  static Module? _connectorModuleCache;

  Future<Module?> getConnectorModule({bool forceRefresh = false}) async {
    if (_connectorModuleCache != null && !forceRefresh) {
      return _connectorModuleCache!;
    }
    try {
      String moduleFor = myPref.getRole();

      if (moduleFor == "partner") {
        moduleFor = "merchant";
      }

      if (moduleFor.isEmpty) {
        return null;
      }

      final response = await _apiManager.get(
        url: '${APIConstants.getConnectorModule}?moduleFor=$moduleFor&includeInactive=false',
      );

      // ⚡ assuming API returns single module object
      _connectorModuleCache = Module.fromJson(response["data"]);
      return _connectorModuleCache;
    } catch (e) {
      rethrow;
    }
  }

  Future<MainCategoryModel> getMainCategory(String? moduleId) async {
    try {
      final response = await _apiManager.get(
        url: '${APIConstants.getMainCategory}?moduleId=$moduleId&includeInactive=false',
      );
      return MainCategoryModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<CategoryResponse> getCategory(String? mainCategoryId) async {
    try {
      final response = await _apiManager.get(
        url: '${APIConstants.getCategory}?mainCategoryId=$mainCategoryId&includeInactive=false',
      );
      return CategoryResponse.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<SubCategoryResponse> getSubCategory(String? categoryId) async {
    try {
      final response = await _apiManager.get(
        url: '${APIConstants.getSubCategory}?categoryId=$categoryId&includeInactive=false',
      );
      return SubCategoryResponse.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<SubCategoryItemResponse> getSubCategoryItem(String? subCategoryId) async {
    try {
      final response = await _apiManager.get(
        url:
            '${APIConstants.getSubCategoryItem}?subCategoryId=$subCategoryId&includeInactive=false',
      );
      return SubCategoryItemResponse.fromJson(response);
    } catch (e) {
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

  Future<MarketplaceProductsResponse> getProducts({
    String? search,
    int page = 1,
    int limit = 20,
    required String categoryProductId,
    required String inventoryType,
    String? minPrice,
    String? maxPrice,
    bool? inStockOnly,
    String? sortBy,
    String? latitude,
    String? longitude,
    String? radiusInKm,
    RxMap<String, String>? appliedSpecFilters,
  }) async {
    try {
      String url =
          '/v1/api/marketplace/inventory?inventoryType=$inventoryType&page=$page&limit=$limit&categoryProductId=$categoryProductId';

      if (search != null && search.isNotEmpty) {
        url += '&search=$search';
      }

      if (minPrice != null && minPrice.isNotEmpty) {
        url += '&minPrice=$minPrice';
      }

      if (maxPrice != null && maxPrice.isNotEmpty) {
        url += '&maxPrice=$maxPrice';
      }

      if (inStockOnly != null && inStockOnly) {
        url += '&inStockOnly=$inStockOnly';
      }

      if (sortBy != null && sortBy.isNotEmpty) {
        url += '&sortBy=$sortBy';
      }

      if (latitude != null && latitude.isNotEmpty) {
        url += '&latitude=$latitude';
      }

      if (longitude != null && longitude.isNotEmpty) {
        url += '&longitude=$longitude';
      }

      if (radiusInKm != null && radiusInKm.isNotEmpty) {
        url += '&radiusInKm=$radiusInKm';
      }

      // ⭐ CONVERT RxMap TO JSON STRING AND ADD TO URL
      if (appliedSpecFilters != null && appliedSpecFilters.isNotEmpty) {
        // Filter out empty values
        final Map<String, String> filteredMap = {};
        appliedSpecFilters.forEach((key, value) {
          if (value.trim().isNotEmpty) {
            filteredMap[key] = value.trim();
          }
        });

        // Convert to JSON string
        if (filteredMap.isNotEmpty) {
          final String filtersJson = jsonEncode(filteredMap);
          // URL encode the JSON string
          url += '&filters=${Uri.encodeComponent(filtersJson)}';

          print('📤 Sending Filters: $filtersJson');
        }
      }

      print('🔗 Final URL: $url');

      final response = await _apiManager.get(url: url);

      return MarketplaceProductsResponse.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      print('❌ Error: $e');
      rethrow;
    }
  }

  Future<ConnectorProductDetail> getInventoryDetails(String inventoryId) async {
    try {
      final url = '/v1/api/marketplace/inventory-details/$inventoryId';
      final response = await _apiManager.get(url: url);
      return ConnectorProductDetail.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> requestConnection(String merchantProfileId) async {
    try {
      final response = await _apiManager.postObject(
        url: '/v1/api/marketplace/connection/request',
        body: {"targetProfileId": merchantProfileId},
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Wishlist: Add an inventory item to wishlist
  Future<dynamic> addToWishlist(String inventoryId, String moduleType) async {
    try {
      final response = await _apiManager.postObject(
        url: '/v1/api/marketplace/connector/wishlist',
        body: {"wishlistItemId": inventoryId, "moduleType": moduleType},
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Wishlist: Remove an inventory item from wishlist
  Future<dynamic> removeFromWishlist(String inventoryId, String moduleType) async {
    try {
      final response = await _apiManager.deleteObject(
        url: '/v1/api/marketplace/connector/wishlist',
        body: {"wishlistItemId": inventoryId, "moduleType": moduleType},
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Wishlist: Get all wishlisted items for the current connector user
  Future<dynamic> getWishlist() async {
    try {
      final response = await _apiManager.get(url: '/v1/api/marketplace/connector/wishlist');
      return response;
    } catch (e) {
      rethrow;
    }
  }
}
