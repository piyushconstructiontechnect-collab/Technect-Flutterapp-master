class MarketplaceProductsResponse {
  final bool success;
  final List<MarketplaceProduct> data;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  MarketplaceProductsResponse({
    required this.success,
    required this.data,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory MarketplaceProductsResponse.fromJson(Map<String, dynamic> json) {
    return MarketplaceProductsResponse(
      success: json['success'] ?? false,
      data: (json['data'] as List<dynamic>? ?? [])
          .map((e) => MarketplaceProduct.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 20,
      totalPages: json['totalPages'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'data': data.map((e) => e.toJson()).toList(),
      'total': total,
      'page': page,
      'limit': limit,
      'totalPages': totalPages,
    };
  }
}

class MarketplaceProduct {
  final String id;
  final String merchantProfileId;
  final MarketplaceMerchantProfile? merchantProfile;
  final String categoryProductId;
  final String inventoryType;
  final String inventorySKU;
  final MarketplaceProductDetails? productDetails;
  final String name;
  final String brand;
  final String? description;
  final List<MarketplaceProductImage>? images;
  final List<dynamic>? videos;
  final String price;
  final String gstPercentage;
  final String gstAmount;
  final String finalPrice;
  final String? addressId;
  final MarketplaceAddress? address;
  final int stock;
  final bool isAvailable;
  final String approvalStatus;
  final String status;
  final String? comment;
  final String? createdAt;
  final String? updatedAt;
  // Wishlist & Connection
  bool isInWishlist;
  String connectionStatus;

  MarketplaceProduct({
    required this.id,
    required this.merchantProfileId,
    this.merchantProfile,
    required this.categoryProductId,
    required this.inventoryType,
    required this.inventorySKU,
    this.productDetails,
    required this.name,
    required this.brand,
    this.description,
    this.images,
    this.videos,
    required this.price,
    required this.gstPercentage,
    required this.gstAmount,
    required this.finalPrice,
    this.addressId,
    this.address,
    required this.stock,
    required this.isAvailable,
    required this.approvalStatus,
    required this.status,
    this.comment,
    this.createdAt,
    this.updatedAt,
    this.isInWishlist = false,
    this.connectionStatus = 'NOT_REQUESTED',
  });

  factory MarketplaceProduct.fromJson(Map<String, dynamic> json) {
    return MarketplaceProduct(
      id: json['id'] ?? '',
      merchantProfileId: json['merchantProfileId'] ?? '',
      merchantProfile: json['merchantProfile'] != null
          ? MarketplaceMerchantProfile.fromJson(json['merchantProfile'] as Map<String, dynamic>)
          : null,
      categoryProductId: json['categoryProductId'] ?? '',
      inventoryType: json['inventoryType'] ?? '',
      inventorySKU: json['inventorySKU'] ?? '',
      productDetails: json['productDetails'] != null
          ? MarketplaceProductDetails.fromJson(json['productDetails'] as Map<String, dynamic>)
          : null,
      name: json['name'] ?? '',
      brand: json['brand'] ?? '',
      description: json['description'],
      images: json['images'] != null
          ? (json['images'] as List).map((i) => MarketplaceProductImage.fromJson(i)).toList()
          : null,
      videos: json['videos'] as List<dynamic>?,
      price: json['price']?.toString() ?? '0.0',
      gstPercentage: json['gstPercentage']?.toString() ?? '0.0',
      gstAmount: json['gstAmount']?.toString() ?? '0.0',
      finalPrice: json['finalPrice']?.toString() ?? '0.0',
      addressId: json['addressId'],
      address: json['address'] != null
          ? MarketplaceAddress.fromJson(json['address'] as Map<String, dynamic>)
          : null,
      stock: json['stock'] ?? 0,
      isAvailable: json['isAvailable'] ?? false,
      approvalStatus: json['approvalStatus'] ?? '',
      status: json['status'] ?? '',
      comment: json['comment'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      isInWishlist: json['isInWishlist'] ?? false,
      connectionStatus: json['connectionStatus'] ?? 'NOT_REQUESTED',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'merchantProfileId': merchantProfileId,
      'merchantProfile': merchantProfile?.toJson(),
      'categoryProductId': categoryProductId,
      'inventoryType': inventoryType,
      'inventorySKU': inventorySKU,
      'productDetails': productDetails?.toJson(),
      'name': name,
      'brand': brand,
      'description': description,
      'images': images?.map((i) => i.toJson()).toList(),
      'videos': videos,
      'price': price,
      'gstPercentage': gstPercentage,
      'gstAmount': gstAmount,
      'finalPrice': finalPrice,
      'addressId': addressId,
      'address': address?.toJson(),
      'stock': stock,
      'isAvailable': isAvailable,
      'approvalStatus': approvalStatus,
      'status': status,
      'comment': comment,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'isInWishlist': isInWishlist,
      'connectionStatus': connectionStatus,
    };
  }
}

class MarketplaceMerchantProfile {
  final String id;
  final String businessName;
  final String? businessEmail;
  final String? businessPhone;
  final String? businessType;
  final MarketplaceProductImage? logo;
  final String? profileStatus;

  MarketplaceMerchantProfile({
    required this.id,
    required this.businessName,
    this.businessEmail,
    this.businessPhone,
    this.businessType,
    this.logo,
    this.profileStatus,
  });

  factory MarketplaceMerchantProfile.fromJson(Map<String, dynamic> json) {
    return MarketplaceMerchantProfile(
      id: json['id'] ?? '',
      businessName: json['businessName'] ?? '',
      businessEmail: json['businessEmail'],
      businessPhone: json['businessPhone'],
      businessType: json['businessType'],
      logo: json['logo'] != null
          ? MarketplaceProductImage.fromJson(json['logo'] as Map<String, dynamic>)
          : null,
      profileStatus: json['profileStatus'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'businessName': businessName,
      'businessEmail': businessEmail,
      'businessPhone': businessPhone,
      'businessType': businessType,
      'logo': logo?.toJson(),
      'profileStatus': profileStatus,
    };
  }
}

class MarketplaceProductDetails {
  final String id;
  final String? note;
  final String? termsAndConditions;
  final String? uom;
  final String? uoc;
  final String? packageType;
  final String? shape;
  final String? texture;
  final String? colour;
  final String? size;
  final String? warehouseDetails;

  MarketplaceProductDetails({
    required this.id,
    this.note,
    this.termsAndConditions,
    this.uom,
    this.uoc,
    this.packageType,
    this.shape,
    this.texture,
    this.colour,
    this.size,
    this.warehouseDetails,
  });

  factory MarketplaceProductDetails.fromJson(Map<String, dynamic> json) {
    return MarketplaceProductDetails(
      id: json['id'] ?? '',
      note: json['note'],
      termsAndConditions: json['termsAndConditions'],
      uom: json['uom'],
      uoc: json['uoc'],
      packageType: json['packageType'],
      shape: json['shape'],
      texture: json['texture'],
      colour: json['colour'],
      size: json['size'],
      warehouseDetails: json['warehouseDetails'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'note': note,
      'termsAndConditions': termsAndConditions,
      'uom': uom,
      'uoc': uoc,
      'packageType': packageType,
      'shape': shape,
      'texture': texture,
      'colour': colour,
      'size': size,
      'warehouseDetails': warehouseDetails,
    };
  }
}

class MarketplaceAddress {
  final String id;
  final String? userId;
  final String? label;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? state;
  final String? pincode;
  final String? country;
  final String? latitude;
  final String? longitude;
  final bool isDefault;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;

  MarketplaceAddress({
    required this.id,
    this.userId,
    this.label,
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.state,
    this.pincode,
    this.country,
    this.latitude,
    this.longitude,
    required this.isDefault,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  /// 🔥 SAFE FROM JSON
  factory MarketplaceAddress.fromJson(Map<String, dynamic> json) {
    return MarketplaceAddress(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString(),
      label: json['label']?.toString(),
      addressLine1: json['addressLine1']?.toString(),
      addressLine2: json['addressLine2']?.toString(),
      city: json['city']?.toString(),
      state: json['state']?.toString(),
      pincode: json['pincode']?.toString(),
      country: json['country']?.toString(),
      latitude: json['latitude']?.toString(),   // ✅ NEW
      longitude: json['longitude']?.toString(), // ✅ NEW
      isDefault: json['isDefault'] == true,     // ✅ SAFE BOOL
      createdAt: json['createdAt']?.toString(),
      updatedAt: json['updatedAt']?.toString(),
      deletedAt: json['deletedAt']?.toString(),
    );
  }

  /// 🔥 TO JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'label': label,
      'addressLine1': addressLine1,
      'addressLine2': addressLine2,
      'city': city,
      'state': state,
      'pincode': pincode,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
      'isDefault': isDefault,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'deletedAt': deletedAt,
    };
  }

  /// 🔥 FULL ADDRESS (UPDATED)
  String get fullAddress {
    final parts = [
      addressLine1,
      addressLine2, // ✅ added
      city,
      state,
      pincode,
      country,
    ].where((p) => p != null && p.isNotEmpty).toList();

    return parts.join(', ');
  }
}
class MarketplaceProductImage {
  final String key;
  final String url;
  final int size;
  final String contentType;
  final String originalName;

  MarketplaceProductImage({
    required this.key,
    required this.url,
    required this.size,
    required this.contentType,
    required this.originalName,
  });

  factory MarketplaceProductImage.fromJson(Map<String, dynamic> json) {
    return MarketplaceProductImage(
      key: json['key'] ?? '',
      url: json['url'] ?? '',
      size: json['size'] ?? 0,
      contentType: json['contentType'] ?? '',
      originalName: json['originalName'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'key': key,
      'url': url,
      'size': size,
      'contentType': contentType,
      'originalName': originalName,
    };
  }
}
