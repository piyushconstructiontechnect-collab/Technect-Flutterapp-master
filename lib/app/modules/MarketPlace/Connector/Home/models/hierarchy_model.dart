class CatalogResponse {
  bool? success;
  List<Module>? data;

  CatalogResponse({this.success, this.data});

  factory CatalogResponse.fromJson(Map<String, dynamic> json) => CatalogResponse(
    success: json["success"],
    data: json["data"] == null
        ? []
        : List<Module>.from(json["data"].map((x) => Module.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "data": data?.map((e) => e.toJson()).toList() ?? [],
  };
}

/* ================= MODULE ================= */

class Module {
  String? id;
  String? name;
  bool? isActive;
  int? sortOrder;
  String? moduleFor;
  DateTime? createdAt;
  DateTime? updatedAt;
  ImageData? image;
  List<SubModule>? subModules;

  Module({
    this.id,
    this.name,
    this.isActive,
    this.sortOrder,
    this.moduleFor,
    this.createdAt,
    this.updatedAt,
    this.image,
    this.subModules,
  });

  factory Module.fromJson(Map<String, dynamic> json) => Module(
    id: json["id"]?.toString(),
    name: json["name"],
    isActive: json["isActive"],
    sortOrder: json["sortOrder"],
    moduleFor: json["moduleFor"],
    createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
    updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
    image: json["image"] == null ? null : ImageData.fromJson(json["image"]),
    subModules: json["subModules"] == null
        ? []
        : List<SubModule>.from(json["subModules"].map((x) => SubModule.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "isActive": isActive,
    "sortOrder": sortOrder,
    "moduleFor": moduleFor,
    "createdAt": createdAt?.toIso8601String(),
    "updatedAt": updatedAt?.toIso8601String(),
    "image": image?.toJson(),
    "subModules": subModules?.map((e) => e.toJson()).toList() ?? [],
  };
}

/* ================= SUB MODULE ================= */

class SubModule {
  String? id;
  String? moduleId;
  String? name;
  bool? isActive;
  int? sortOrder;
  DateTime? createdAt;
  DateTime? updatedAt;
  ImageData? image;
  List<Category>? categories;

  SubModule({
    this.id,
    this.moduleId,
    this.name,
    this.isActive,
    this.sortOrder,
    this.createdAt,
    this.updatedAt,
    this.image,
    this.categories,
  });

  factory SubModule.fromJson(Map<String, dynamic> json) => SubModule(
    id: json["id"]?.toString(),
    moduleId: json["moduleId"]?.toString(),
    name: json["name"],
    isActive: json["isActive"],
    sortOrder: json["sortOrder"],
    createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
    updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
    image: json["image"] == null ? null : ImageData.fromJson(json["image"]),
    categories: json["categories"] == null
        ? []
        : List<Category>.from(json["categories"].map((x) => Category.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "moduleId": moduleId,
    "name": name,
    "isActive": isActive,
    "sortOrder": sortOrder,
    "createdAt": createdAt?.toIso8601String(),
    "updatedAt": updatedAt?.toIso8601String(),
    "image": image?.toJson(),
    "categories": categories?.map((e) => e.toJson()).toList() ?? [],
  };
}

/* ================= CATEGORY ================= */

class Category {
  String? id;
  String? categoryId;
  String? name;
  bool? isActive;
  int? sortOrder;
  ImageData? image;
  DateTime? createdAt;
  DateTime? updatedAt;
  List<SubCategory>? subCategories;

  Category({
    this.id,
    this.categoryId,
    this.name,
    this.isActive,
    this.sortOrder,
    this.image,
    this.createdAt,
    this.updatedAt,
    this.subCategories,
  });

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: json["id"]?.toString(),
    categoryId: json["mainCategoryId"]?.toString(),
    name: json["name"],
    isActive: json["isActive"],
    sortOrder: json["sortOrder"],
    image: json["image"] == null ? null : ImageData.fromJson(json["image"]),
    createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
    updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
    subCategories: json["subCategories"] == null
        ? []
        : List<SubCategory>.from(json["subCategories"].map((x) => SubCategory.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "mainCategoryId": categoryId,
    "name": name,
    "isActive": isActive,
    "sortOrder": sortOrder,
    "image": image?.toJson(),
    "createdAt": createdAt?.toIso8601String(),
    "updatedAt": updatedAt?.toIso8601String(),
    "subCategories": subCategories?.map((e) => e.toJson()).toList() ?? [],
  };
}

/* ================= SUB CATEGORY ================= */

class SubCategory {
  String? id;
  String? categoryId;
  String? name;
  bool? isActive;
  int? sortOrder;
  ImageData? image;
  DateTime? createdAt;
  DateTime? updatedAt;
  List<Product>? products;
  List<DynamicFilter>? dynamicFilters;

  SubCategory({
    this.id,
    this.categoryId,
    this.name,
    this.isActive,
    this.sortOrder,
    this.image,
    this.createdAt,
    this.updatedAt,
    this.products,
    this.dynamicFilters,
  });

  factory SubCategory.fromJson(Map<String, dynamic> json) => SubCategory(
    id: json["id"]?.toString(),
    categoryId: json["categoryId"]?.toString(),
    name: json["name"],
    isActive: json["isActive"],
    sortOrder: json["sortOrder"],
    image: json["image"] == null ? null : ImageData.fromJson(json["image"]),
    createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
    updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
    products: json["products"] == null
        ? []
        : List<Product>.from(json["products"].map((x) => Product.fromJson(x))),
    dynamicFilters: json["dynamicFilters"] == null
        ? []
        : List<DynamicFilter>.from(json["dynamicFilters"].map((x) => DynamicFilter.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "categoryId": categoryId,
    "name": name,
    "isActive": isActive,
    "sortOrder": sortOrder,
    "image": image?.toJson(),
    "createdAt": createdAt?.toIso8601String(),
    "updatedAt": updatedAt?.toIso8601String(),
    "products": products?.map((e) => e.toJson()).toList() ?? [],
    "dynamicFilters": dynamicFilters?.map((e) => e.toJson()).toList() ?? [],
  };
}

/* ================= PRODUCT ================= */

class Product {
  String? id;
  String? subCategoryId;
  String? name;
  bool? isActive;
  int? sortOrder;
  ImageData? image;
  DateTime? createdAt;
  DateTime? updatedAt;

  Product({
    this.id,
    this.subCategoryId,
    this.name,
    this.isActive,
    this.sortOrder,
    this.image,
    this.createdAt,
    this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json["id"]?.toString(),
    subCategoryId: json["subCategoryId"]?.toString(),
    name: json["name"],
    isActive: json["isActive"],
    sortOrder: json["sortOrder"],
    image: json["image"] == null ? null : ImageData.fromJson(json["image"]),
    createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
    updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "subCategoryId": subCategoryId,
    "name": name,
    "isActive": isActive,
    "sortOrder": sortOrder,
    "image": image?.toJson(),
    "createdAt": createdAt?.toIso8601String(),
    "updatedAt": updatedAt?.toIso8601String(),
  };
}

/* ================= IMAGE ================= */

class ImageData {
  String? key;
  String? url;
  int? size;
  String? contentType;
  String? originalName;

  ImageData({this.key, this.url, this.size, this.contentType, this.originalName});

  factory ImageData.fromJson(Map<String, dynamic> json) => ImageData(
    key: json["key"],
    url: json["url"],
    size: json["size"],
    contentType: json["contentType"],
    originalName: json["originalName"],
  );

  Map<String, dynamic> toJson() => {
    "key": key,
    "url": url,
    "size": size,
    "contentType": contentType,
    "originalName": originalName,
  };
}

/* ================= DYNAMIC FILTER ================= */
class DynamicFilter {
  String? id;
  String? categoryProductId;
  String? filterName;
  String? filterLabel;
  String? filterType;
  List<String>? filterOptions;
  String? unit;
  String? maxValue;
  String? minValue;
  String? filterValue;
  String? selectType;
  bool? isRequired;
  bool? isActive;
  int? sortOrder;
  String? createdAt;
  String? updatedAt;

  DynamicFilter({
    this.id,
    this.categoryProductId,
    this.filterName,
    this.filterLabel,
    this.filterType,
    this.filterOptions,
    this.unit,
    this.maxValue,
    this.minValue,
    this.filterValue,
    this.selectType,
    this.isRequired,
    this.isActive,
    this.sortOrder,
    this.createdAt,
    this.updatedAt,
  });

  DynamicFilter.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    categoryProductId = json['categoryProductId'];
    filterName = json['filterName'];
    filterLabel = json['filterLabel'];
    filterType = json['filterType'];
    if (json['filterOptions'] != null) {
      filterOptions = json['filterOptions'].cast<String>();
    }
    unit = json['unit'];
    maxValue = json['maxValue'];
    minValue = json['minValue'];
    filterValue = json['filterValue'];
    selectType = json['selectType'];
    isRequired = json['isRequired'];
    isActive = json['isActive'];
    sortOrder = json['sortOrder'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['categoryProductId'] = categoryProductId;
    data['filterName'] = filterName;
    data['filterLabel'] = filterLabel;
    data['filterType'] = filterType;
    data['filterOptions'] = filterOptions;
    data['unit'] = unit;
    data['maxValue'] = maxValue;
    data['minValue'] = minValue;
    data['filterValue'] = filterValue;
    data['selectType'] = selectType;
    data['isRequired'] = isRequired;
    data['isActive'] = isActive;
    data['sortOrder'] = sortOrder;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}
