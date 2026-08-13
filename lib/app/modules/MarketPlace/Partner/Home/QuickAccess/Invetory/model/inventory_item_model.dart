import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/ProfileModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Product/ProductManagement/model/product_model.dart';
import 'package:intl/intl.dart';

class InventoryListResponse {
  final bool? success;
  final List<InventoryItem>? data;
  final int? total;
  final int? page;
  final int? limit;
  final int? totalPages;

  InventoryListResponse({
    this.success,
    this.data,
    this.total,
    this.page,
    this.limit,
    this.totalPages,
  });

  factory InventoryListResponse.fromJson(Map<String, dynamic> json) => InventoryListResponse(
    success: json["success"],
    data: json["data"] == null
        ? []
        : List<InventoryItem>.from(json["data"].map((x) => InventoryItem.fromJson(x))),
    total: json["total"],
    page: json["page"],
    limit: json["limit"],
    totalPages: json["totalPages"],
  );
}

class InventoryItem {
  final String? id;
  final String? merchantProfileId;
  final MerchantProfile? merchantProfile;
  final String? categoryProductId;
  final Map<String, dynamic>? categoryProduct;
  final String? inventoryType;
  final String? inventorySKU;
  final ProductDetails? productDetails;
  final String? name;
  final String? brand;
  final String? description;
  final List<ProductImage>? images;
  final List<dynamic>? videos;
  final num? price;
  final num? gstPercentage;
  final num? gstAmount;
  final num? finalPrice;
  final ManufacturerAddress? address;
  final String? addressId;
  final int? stock;
  final bool? isAvailable;
  final String? approvalStatus;
  final String? status;
  final String? comment;
  final String? unit;
  final String? note;
  final String? termsAndConditions;
  final String? uoc;
  final String? createdAt;
  final String? updatedAt;

  InventoryItem({
    this.id,
    this.merchantProfileId,
    this.merchantProfile,
    this.categoryProductId,
    this.categoryProduct,
    this.inventoryType,
    this.inventorySKU,
    this.productDetails,
    this.name,
    this.brand,
    this.description,
    this.images,
    this.videos,
    this.price,
    this.gstPercentage,
    this.gstAmount,
    this.finalPrice,
    this.address,
    this.addressId,
    this.stock,
    this.isAvailable,
    this.approvalStatus,
    this.status,
    this.comment,
    this.unit,
    this.note,
    this.termsAndConditions,
    this.uoc,
    this.createdAt,
    this.updatedAt,
  });

  factory InventoryItem.fromJson(Map<String, dynamic> json) => InventoryItem(
    id: json["id"],
    merchantProfileId: json["merchantProfileId"],
    merchantProfile: json["merchantProfile"] == null
        ? null
        : MerchantProfile.fromJson(json["merchantProfile"]),
    categoryProductId: json["categoryProductId"],
    categoryProduct: json["categoryProduct"],
    inventoryType: json["inventoryType"],
    inventorySKU: json["inventorySKU"],
    productDetails: json["productDetails"] == null
        ? null
        : ProductDetails.fromJson(json["productDetails"]),
    name: json["name"],
    brand: json["brand"],
    description: json["description"],
    images: json["images"] == null
        ? []
        : List<ProductImage>.from(json["images"].map((x) => ProductImage.fromJson(x))),
    videos: json["videos"] == null ? [] : List<dynamic>.from(json["videos"].map((x) => x)),
    price: json["price"] != null ? num.tryParse(json["price"].toString()) : null,
    gstPercentage: json["gstPercentage"] != null
        ? num.tryParse(json["gstPercentage"].toString())
        : null,
    gstAmount: json["gstAmount"] != null ? num.tryParse(json["gstAmount"].toString()) : null,
    finalPrice: json["finalPrice"] != null ? num.tryParse(json["finalPrice"].toString()) : null,
    address: json["address"] == null ? null : ManufacturerAddress.fromJson(json["address"]),
    addressId: json["addressId"],
    stock: json["stock"] != null ? int.tryParse(json["stock"].toString()) : null,
    isAvailable: json["isAvailable"],
    approvalStatus: json["approvalStatus"],
    status: json["status"],
    comment: json["comment"],
    unit: json["unit"],
    note: json["note"],
    termsAndConditions: json["termsAndConditions"],
    uoc: json["uoc"],
    createdAt: json["createdAt"],
    updatedAt: json["updatedAt"],
  );

  String get formattedPrice => "₹${finalPrice?.toDouble().toStringAsFixed(2) ?? '0.00'}";

  String get categoryProductName => (categoryProduct?['name'] as String?) ?? '';

  String get formattedDate {
    if (createdAt == null) return '';
    try {
      final dt = DateTime.parse(createdAt!);
      return DateFormat('dd MMM yyyy, hh:mm a').format(dt);
    } catch (_) {
      return '';
    }
  }

  bool get isApproved => approvalStatus == 'approved';
  bool get isPending => approvalStatus == 'pending';
  bool get isRejected => approvalStatus == 'rejected';

  Product toProduct() {
    return Product(
      id: id,
      productName: name,
      productDescription: description,
      brand: brand,
      images: images,
      price: price?.toString(),
      gstPercentage: gstPercentage?.toString(),
      gstAmount: gstAmount?.toString(),
      totalAmount: finalPrice?.toString(),
      stockQty: stock,
      approvalStatus: approvalStatus,
      status: status,
      productVideo: videos != null && videos!.isNotEmpty ? videos!.first.toString() : null,
      merchantProfileId: int.tryParse(merchantProfileId ?? ""),
      productNote: productDetails?.note ?? note,
      termsAndConditions: productDetails?.termsAndConditions ?? termsAndConditions,
      uom: productDetails?.uom ?? unit,
      uoc: productDetails?.uoc ?? uoc,
      warehouseType: productDetails?.warehouseDetails,
      stockYardAddress: address?.fullAddress,
      mainCategoryId: categoryProduct?['mainCategoryId'] != null
          ? int.tryParse(categoryProduct!['mainCategoryId'].toString())
          : null,
      subCategoryId: categoryProduct?['subCategoryId'] != null
          ? int.tryParse(categoryProduct!['subCategoryId'].toString())
          : null,
      categoryProductId: categoryProduct?['categoryProductId'] != null
          ? int.tryParse(categoryProduct!['categoryProductId'].toString())
          : categoryProductId != null
          ? int.tryParse(categoryProductId!)
          : null,
      productSubCategoryId: categoryProduct?['productSubCategoryId'] != null
          ? int.tryParse(categoryProduct!['productSubCategoryId'].toString())
          : null,
      filterValues: {
        if (productDetails?.packageType != null) "Package type": productDetails!.packageType,
        if (productDetails?.shape != null) "Shape": productDetails!.shape,
        if (productDetails?.texture != null) "Texture": productDetails!.texture,
        if (productDetails?.colour != null) "Color": productDetails!.colour,
        if (productDetails?.size != null) "Package size": productDetails!.size,
        if (productDetails?.finenessModules != null)
          "Fineness module": productDetails!.finenessModules,
        if (productDetails?.specificGravity != null)
          "Specific Gravity": productDetails!.specificGravity,
        if (productDetails?.bulkDensity != null) "Bulk Density": productDetails!.bulkDensity,
        if (productDetails?.waterAbsorption != null)
          "Water Absorption": productDetails!.waterAbsorption,
        if (productDetails?.moistureContent != null)
          "Moisture content": productDetails!.moistureContent,
        if (productDetails?.clayDustContent != null)
          "Clay and Dust content": productDetails!.clayDustContent,
        if (productDetails?.siltContent != null) "Silt Content": productDetails!.siltContent,
      },
    );
  }
}

class ProductDetails {
  final String? id;
  final String? inventoryId;
  final String? warehouseDetails;
  final String? note;
  final String? termsAndConditions;
  final String? uom;
  final String? uoc;
  final String? packageType;
  final String? shape;
  final String? texture;
  final String? colour;
  final String? size;
  final String? finenessModules;
  final num? specificGravity;
  final num? bulkDensity;
  final num? waterAbsorption;
  final num? moistureContent;
  final num? clayDustContent;
  final num? siltContent;
  final String? machineType;

  ProductDetails({
    this.id,
    this.inventoryId,
    this.warehouseDetails,
    this.note,
    this.termsAndConditions,
    this.uom,
    this.uoc,
    this.packageType,
    this.shape,
    this.texture,
    this.colour,
    this.size,
    this.finenessModules,
    this.specificGravity,
    this.bulkDensity,
    this.waterAbsorption,
    this.moistureContent,
    this.clayDustContent,
    this.siltContent,
    this.machineType,
  });

  factory ProductDetails.fromJson(Map<String, dynamic> json) => ProductDetails(
    id: json["id"],
    inventoryId: json["inventoryId"],
    warehouseDetails: json["warehouseDetails"],
    note: json["note"],
    termsAndConditions: json["termsAndConditions"],
    uom: json["uom"],
    uoc: json["uoc"],
    packageType: json["packageType"],
    shape: json["shape"],
    texture: json["texture"],
    colour: json["colour"],
    size: json["size"],
    finenessModules: json["finenessModules"],
    specificGravity: json["specificGravity"] != null
        ? num.tryParse(json["specificGravity"].toString())
        : null,
    bulkDensity: json["bulkDensity"] != null ? num.tryParse(json["bulkDensity"].toString()) : null,
    waterAbsorption: json["waterAbsorption"] != null
        ? num.tryParse(json["waterAbsorption"].toString())
        : null,
    moistureContent: json["moistureContent"] != null
        ? num.tryParse(json["moistureContent"].toString())
        : null,
    clayDustContent: json["clayDustContent"] != null
        ? num.tryParse(json["clayDustContent"].toString())
        : null,
    siltContent: json["siltContent"] != null ? num.tryParse(json["siltContent"].toString()) : null,
    machineType: json["machineType"],
  );
}
