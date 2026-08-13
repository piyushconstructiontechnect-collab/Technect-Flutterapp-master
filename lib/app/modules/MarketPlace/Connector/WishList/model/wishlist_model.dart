import 'dart:developer';

import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/marketplace_products_model.dart';

class AllWishListModel {
  bool? success;
  String? message;
  List<MarketplaceProduct>? data;
  List<String>? wishlistItemIds;
  Pagination? pagination;

  AllWishListModel({this.success, this.message, this.data, this.wishlistItemIds, this.pagination});

  AllWishListModel.fromJson(Map<String, dynamic> json) {
    // success might be in different forms, let's be flexible
    success = json['success'] ?? (json['data'] != null);
    message = json['message'];

    if (json['data'] != null && json['data'] is List) {
      data = <MarketplaceProduct>[];
      wishlistItemIds = <String>[];

      final List dataList = json['data'];
      log("Parsing AllWishListModel - data count: ${dataList.length}");

      for (final v in dataList) {
        if (v != null && v is Map) {
          final item = Map<String, dynamic>.from(v);
          if (item['inventory'] != null) {
            final productJson = Map<String, dynamic>.from(item['inventory']);

            // Inject merchant info if available
            if (item['merchant'] != null) {
              productJson['merchantProfile'] = item['merchant'];
            }

            // Inject wishlist info
            productJson['isInWishlist'] = true;
            productJson['wishlistItemId'] = item['wishlistItemId'];

            // Also check for connectionStatus at root
            if (item['connectionStatus'] != null) {
              productJson['connectionStatus'] = item['connectionStatus'];
            }

            try {
              data!.add(MarketplaceProduct.fromJson(productJson));
              if (item['wishlistItemId'] != null) {
                wishlistItemIds!.add(item['wishlistItemId'].toString());
              }
            } catch (e) {
              log("Error parsing wishlist item: $e");
            }
          } else {
            log("Skipping wishlist item: inventory is null");
          }
        }
      }
    } else {
      log("Wishlist response data is null or not a list");
    }

    // Check both 'meta' and 'pagination' keys
    final paginationJson = json['meta'] ?? json['pagination'];
    pagination = paginationJson != null ? Pagination.fromJson(paginationJson) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = <String, dynamic>{};
    json['success'] = success;
    json['message'] = message;
    if (data != null) {
      json['data'] = data!.map((v) => v.toJson()).toList();
    }
    if (pagination != null) {
      json['meta'] = pagination!.toJson();
    }
    return json;
  }
}

class Pagination {
  int? total;
  int? limit;
  int? offset;
  int? currentPage;
  int? totalPages;
  bool? hasNext;
  bool? hasPrev;

  Pagination({
    this.total,
    this.limit,
    this.offset,
    this.currentPage,
    this.totalPages,
    this.hasNext,
    this.hasPrev,
  });

  Pagination.fromJson(Map<String, dynamic> json) {
    total = json['total'] ?? json['total_count'] ?? 0;
    limit = json['limit'] ?? 20;
    offset = json['offset'] ?? 0;
    currentPage = json['current_page'] ?? json['page'] ?? 1;
    totalPages = json['total_pages'] ?? json['totalPages'] ?? 1;
    hasNext = json['has_next'] ?? json['hasNext'] ?? false;
    hasPrev = json['has_prev'] ?? json['hasPrev'] ?? false;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['total'] = total;
    data['limit'] = limit;
    data['offset'] = offset;
    data['current_page'] = currentPage;
    data['total_pages'] = totalPages;
    data['has_next'] = hasNext;
    data['has_prev'] = hasPrev;
    return data;
  }
}
