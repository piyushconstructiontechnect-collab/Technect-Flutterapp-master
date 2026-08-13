import 'dart:developer';

import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/widgets/error_sheet.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/marketplace_products_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/services/connector_home_service.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/WishList/model/wishlist_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/WishList/services/WishListService.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Connection/components/connection_dialogs.dart';

class WishListController extends GetxController {
  RxBool isLoading = false.obs;
  RxBool isLoadMore = false.obs;
  final WishListServices _service = WishListServices();
  final ConnectorHomeService _connectorHomeService = ConnectorHomeService();

  Rx<AllWishListModel> productListModel = AllWishListModel().obs;
  RxList<MarketplaceProduct> filteredProducts = <MarketplaceProduct>[].obs;

  // Pagination
  int currentPage = 1;
  int totalPages = 1;
  bool hasMore = true;
  final ScrollController scrollController = ScrollController();

  // UI state
  final RxBool isGridView = true.obs;
  final RxMap<String, String> connectionStatuses = <String, String>{}.obs;

  // Track wishlist state locally for UI updates
  final RxSet<String> wishlistIds = <String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    fetchWishList();
    scrollController.addListener(_onScroll);
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  void _onScroll() {
    if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 200) {
      if (!isLoading.value && !isLoadMore.value && hasMore) {
        loadMore();
      }
    }
  }

  Future<void> loadMore() async {
    if (currentPage < totalPages) {
      currentPage++;
      await fetchWishList(isRefresh: false);
    } else {
      hasMore = false;
    }
  }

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

  Future<void> showConnectConfirmationDialog(
    String merchantId,
    String inventoryId,
    String businessName,
  ) async {
    final currentStatus = connectionStatuses[inventoryId] ?? 'Connect';
    if (currentStatus == 'Requested' || currentStatus == 'Connected') {
      Get.snackbar("Info", "Connection request already pending.");
      return;
    }

    ConnectionDialogs.showConnectDialog(
      context: Get.context!,
      businessName: businessName,
      onConfirm: () => _requestConnection(merchantId, inventoryId),
    );
  }

  Future<void> _requestConnection(String merchantId, String inventoryId) async {
    try {
      isLoading.value = true;
      final response = await _connectorHomeService.requestConnection(merchantId);

      if (response['success'] == true) {
        connectionStatuses[inventoryId] = 'Requested';
        Get.snackbar(
          "Success",
          "Connection request sent successfully",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade50,
        );
        fetchWishList();
      } else {
        final msg = response['message'] ?? "Failed to request connection";
        showErrorSheet(msg);
      }
    } catch (e) {
      showErrorSheet("Failed to send connection request. Please try again.");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchWishList({bool isRefresh = true}) async {
    try {
      log("Fetching wishlist - isRefresh: $isRefresh, Page: $currentPage");
      if (isRefresh) {
        isLoading.value = true;
        currentPage = 1;
        filteredProducts.clear();
        connectionStatuses.clear();
        wishlistIds.clear();
      } else {
        isLoadMore.value = true;
      }

      final connectorProfileId = Get.find<CommonController>()
          .profileDataM
          .value
          .connectorProfile
          ?.id
          ?.toString();

      if (connectorProfileId == null) {
        log("Cannot fetch wishlist: Connector profile ID is null");
        return;
      }

      final result = await _service.allWishList(
        connectorProfileId: connectorProfileId,
        page: currentPage,
        limit: 20,
      );

      // Check for success or data existence
      if (result.data != null) {
        productListModel.value = result;
        final newData = result.data ?? [];
        log("Fetched ${newData.length} wishlist items");

        if (isRefresh) {
          filteredProducts.assignAll(newData);
        } else {
          filteredProducts.addAll(newData);
        }

        // Update pagination meta
        totalPages = result.pagination?.totalPages ?? 1;
        hasMore = (result.pagination?.hasNext ?? false) || (currentPage < totalPages);

        // Update local wishlist tracking and connection statuses
        for (final MarketplaceProduct p in newData) {
          wishlistIds.add(p.id);
          if (p.connectionStatus.isNotEmpty) {
            connectionStatuses[p.id] = _mapConnectionStatus(p.connectionStatus);
          }
        }
      } else {
        log("Wishlist API returned no data or success false");
      }
    } catch (e) {
      log("Error fetching wishlist: $e");
    } finally {
      isLoading.value = false;
      isLoadMore.value = false;
    }
  }

  Future<void> toggleWishlist(String inventoryId, String moduleType) async {
    final wasInWishlist = wishlistIds.contains(inventoryId);
    log("Toggling wishlist for $inventoryId - currently in: $wasInWishlist");

    // Optimistic toggle
    if (wasInWishlist) {
      wishlistIds.remove(inventoryId);
      filteredProducts.removeWhere((p) => p.id == inventoryId);
    } else {
      wishlistIds.add(inventoryId);
    }

    try {
      dynamic response;
      if (wasInWishlist) {
        response = await _connectorHomeService.removeFromWishlist(inventoryId, moduleType);
      } else {
        response = await _connectorHomeService.addToWishlist(inventoryId, moduleType);
      }

      log("Wishlist toggle response: $response");

      if (response['success'] == true) {
        if (!wasInWishlist) {
          // If added, re-fetch to get the full product object in the list
          await fetchWishList();
        }
      } else {
        // Revert on failure or handle 409
        if (response['message']?.toString().contains("already in wishlist") ?? false) {
          log("Item already in wishlist, updating local state only");
          await fetchWishList();
        } else {
          await fetchWishList();
        }
      }
    } catch (e) {
      log("Error toggling wishlist: $e");
      await fetchWishList();
    }
  }
}
