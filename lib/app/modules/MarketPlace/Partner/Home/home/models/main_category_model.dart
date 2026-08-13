class MainCategoryModel {
  bool success;
  List<MainCategoryData> data;

  MainCategoryModel({
    this.success = false,
    List<MainCategoryData>? data,
  }) : data = data ?? [];

  factory MainCategoryModel.fromJson(Map<String, dynamic> json) {
    return MainCategoryModel(
      success: json['success'] ?? false,
      data: (json['data'] as List? ?? [])
          .map((e) => MainCategoryData.fromJson(
        Map<String, dynamic>.from(e ?? {}),
      ))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "success": success,
      "data": data.map((e) => e.toJson()).toList(),
    };
  }
}

class MainCategoryData {
  String id;
  String moduleId;
  String name;
  bool isActive;
  int sortOrder;
  String createdAt;
  String updatedAt;
  MainCategoryImage? image;

  MainCategoryData({
    this.id = '',
    this.moduleId = '',
    this.name = '',
    this.isActive = false,
    this.sortOrder = 0,
    this.createdAt = '',
    this.updatedAt = '',
    this.image,
  });

  factory MainCategoryData.fromJson(Map<String, dynamic> json) {
    return MainCategoryData(
      id: json['id']?.toString() ?? '',
      moduleId: json['moduleId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      isActive: json['isActive'] ?? false,
      sortOrder: json['sortOrder'] ?? 0,
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
      image: json['image'] != null
          ? MainCategoryImage.fromJson(
        Map<String, dynamic>.from(json['image']),
      )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "moduleId": moduleId,
      "name": name,
      "isActive": isActive,
      "sortOrder": sortOrder,
      "createdAt": createdAt,
      "updatedAt": updatedAt,
      "image": image?.toJson(),
    };
  }
}
class MainCategoryImage {
  String key;
  String url;
  String contentType;
  int size;
  String originalName;

  MainCategoryImage({
    this.key = '',
    this.url = '',
    this.contentType = '',
    this.size = 0,
    this.originalName = '',
  });

  factory MainCategoryImage.fromJson(Map<String, dynamic> json) {
    return MainCategoryImage(
      key: json['key']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
      contentType: json['contentType']?.toString() ?? '',
      size: json['size'] ?? 0,
      originalName: json['originalName']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "key": key,
      "url": url,
      "contentType": contentType,
      "size": size,
      "originalName": originalName,
    };
  }
}