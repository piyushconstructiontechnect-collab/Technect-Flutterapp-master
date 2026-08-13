import 'dart:convert';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/AddressModel.dart';

class ProjectListModel {
  final bool success;
  final List<ConnectorProject> data;
  final int total;
  final int page;
  final int limit;

  ProjectListModel({
    required this.success,
    required this.data,
    required this.total,
    required this.page,
    required this.limit,
  });

  factory ProjectListModel.fromJson(Map<String, dynamic> json) {
    return ProjectListModel(
      success: json['success'] ?? false,
      data:
          (json['data'] as List<dynamic>?)?.map((e) => ConnectorProject.fromJson(e)).toList() ?? [],
      total: json['total'] ?? 0,
      page: json['page'] ?? 0,
      limit: json['limit'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'data': data.map((e) => e.toJson()).toList(),
      'total': total,
      'page': page,
      'limit': limit,
    };
  }
}

class ProjectFilter {
  String? search;
  String? status;
  String? projectType;
  double? latitude;
  double? longitude;
  int? radiusInKm;
  Map<String, String>? filters;
  String? sortBy;

  ProjectFilter({
    this.search,
    this.status,
    this.projectType,
    this.latitude,
    this.longitude,
    this.radiusInKm,
    this.filters,
    this.sortBy,
  });

  ProjectFilter copyWith({
    String? search,
    String? status,
    String? projectType,
    double? latitude,
    double? longitude,
    int? radiusInKm,
    Map<String, String>? filters,
    String? sortBy,
  }) {
    return ProjectFilter(
      search: search ?? this.search,
      status: status ?? this.status,
      projectType: projectType ?? this.projectType,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radiusInKm: radiusInKm ?? this.radiusInKm,
      filters: filters ?? this.filters,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  Map<String, String> toQueryParams() {
    final Map<String, String> params = {};
    if (search != null && search!.isNotEmpty) params['search'] = search!;
    if (status != null && status!.isNotEmpty) params['status'] = status!;
    if (projectType != null && projectType!.isNotEmpty) params['projectType'] = projectType!;
    if (latitude != null) params['latitude'] = latitude!.toString();
    if (longitude != null) params['longitude'] = longitude!.toString();
    if (radiusInKm != null) params['radiusInKm'] = radiusInKm!.toString();
    if (sortBy != null && sortBy!.isNotEmpty) params['sortBy'] = sortBy!;
    if (filters != null && filters!.isNotEmpty) {
      params['filters'] = jsonEncode(filters);
    }
    return params;
  }
}

// ─── Connector Profile ────────────────────────────────────────────────────────

class VerificationDetails {
  final String name;
  final String gender;
  final String status;
  final String address;
  final String dateOfBirth;

  VerificationDetails({
    required this.name,
    required this.gender,
    required this.status,
    required this.address,
    required this.dateOfBirth,
  });

  factory VerificationDetails.fromJson(Map<String, dynamic> json) {
    return VerificationDetails(
      name: json['name'] ?? '',
      gender: json['gender'] ?? '',
      status: json['status'] ?? '',
      address: json['address'] ?? '',
      dateOfBirth: json['dateOfBirth'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'gender': gender,
    'status': status,
    'address': address,
    'dateOfBirth': dateOfBirth,
  };
}

class PocDetails {
  final String pocName;
  final String pocEmail;
  final String pocPhone;
  final String pocDesignation;
  final String pocAlternatePhone;

  PocDetails({
    required this.pocName,
    required this.pocEmail,
    required this.pocPhone,
    required this.pocDesignation,
    required this.pocAlternatePhone,
  });

  factory PocDetails.fromJson(Map<String, dynamic> json) {
    return PocDetails(
      pocName: json['pocName'] ?? '',
      pocEmail: json['pocEmail'] ?? '',
      pocPhone: json['pocPhone'] ?? '',
      pocDesignation: json['pocDesignation'] ?? '',
      pocAlternatePhone: json['pocAlternatePhone'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'pocName': pocName,
    'pocEmail': pocEmail,
    'pocPhone': pocPhone,
    'pocDesignation': pocDesignation,
    'pocAlternatePhone': pocAlternatePhone,
  };
}

class ConnectorProfile {
  final String id;
  final String ownerUserId;
  final String verificationType;
  final String profileStatus;
  final VerificationDetails? verificationDetails;
  final PocDetails? pocDetails;
  final String createdAt;
  final String updatedAt;

  ConnectorProfile({
    required this.id,
    required this.ownerUserId,
    required this.verificationType,
    required this.profileStatus,
    this.verificationDetails,
    this.pocDetails,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ConnectorProfile.fromJson(Map<String, dynamic> json) {
    return ConnectorProfile(
      id: json['id'] ?? '',
      ownerUserId: json['ownerUserId'] ?? '',
      verificationType: json['verificationType'] ?? '',
      profileStatus: json['profileStatus'] ?? '',
      verificationDetails: json['verificationDetails'] != null
          ? VerificationDetails.fromJson(json['verificationDetails'])
          : null,
      pocDetails: json['pocDetails'] != null ? PocDetails.fromJson(json['pocDetails']) : null,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'ownerUserId': ownerUserId,
    'verificationType': verificationType,
    'profileStatus': profileStatus,
    'verificationDetails': verificationDetails?.toJson(),
    'pocDetails': pocDetails?.toJson(),
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };

  /// Convenience getter: returns the connector's display name.
  /// Prefers POC name, falls back to verification name.
  String get displayName => pocDetails?.pocName.isNotEmpty == true
      ? pocDetails!.pocName
      : verificationDetails?.name ?? '';

  /// Convenience getter: returns the best available phone.
  String get displayPhone => pocDetails?.pocPhone ?? '';
}

// ─── Project ──────────────────────────────────────────────────────────────────

class ConnectorProject {
  final String id;
  final String connectorProfileId;
  final ConnectorProfile? connectorProfile;
  final String name;
  final String code;
  final String area;
  final String addressId;
  final ConnectorProjectAddress? address;
  final int numberOfFloors;
  final String projectType;
  final String status;
  final String description;
  final String comment;
  final String approvalStatus;
  final List<ProjectFile> images;
  final bool isActive;
  final String createdAt;
  final String updatedAt;

  ConnectorProject({
    required this.id,
    required this.connectorProfileId,
    this.connectorProfile,
    required this.name,
    required this.code,
    required this.area,
    required this.addressId,
    this.address,
    required this.numberOfFloors,
    required this.projectType,
    required this.status,
    required this.description,
    required this.comment,
    required this.approvalStatus,
    required this.images,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ConnectorProject.fromJson(Map<String, dynamic> json) {
    return ConnectorProject(
      id: json['id'] ?? '',
      connectorProfileId: json['connectorProfileId'] ?? '',
      connectorProfile: json['connectorProfile'] != null
          ? ConnectorProfile.fromJson(json['connectorProfile'])
          : null,
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      area: json['area'] ?? '',
      addressId: json['addressId'] ?? '',
      address: json['address'] != null && json['address'] is Map<String, dynamic>
          ? ConnectorProjectAddress.fromJson(json['address'] as Map<String, dynamic>)
          : null,
      numberOfFloors: json['numberOfFloors'] ?? 0,
      projectType: json['projectType'] ?? '',
      status: json['status'] ?? '',
      description: json['description'] ?? '',
      comment: json['comment'] ?? '',
      approvalStatus: json['approvalStatus'] ?? '',
      images:
          (json['images'] as List<dynamic>?)?.map((e) {
            // API returns either a Map (real data) or a plain String (legacy/test data)
            if (e is Map<String, dynamic>) {
              return ProjectFile.fromJson(e);
            } else {
              return ProjectFile(
                key: '',
                url: e.toString(),
                size: 0,
                contentType: '',
                originalName: '',
              );
            }
          }).toList() ??
          [],
      isActive: json['isActive'] ?? false,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'connectorProfileId': connectorProfileId,
      'connectorProfile': connectorProfile?.toJson(),
      'name': name,
      'code': code,
      'area': area,
      'addressId': addressId,
      'address': address?.toJson(),
      'numberOfFloors': numberOfFloors,
      'projectType': projectType,
      'status': status,
      'description': description,
      'comment': comment,
      'approvalStatus': approvalStatus,
      'images': images.map((e) => e.toJson()).toList(),
      'isActive': isActive,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  /// Convenience getter for display
  String get displayAddress => address?.fullAddress ?? "";
}

class ConnectorProjectAddress {
  final String id;
  final String userId;
  final String label;
  final String addressLine1;
  final String addressLine2;
  final String city;
  final String state;
  final String pincode;
  final String country;
  final String latitude;
  final String longitude;
  final bool isDefault;
  final String createdAt;
  final String updatedAt;
  final String? deletedAt;

  ConnectorProjectAddress({
    required this.id,
    required this.userId,
    required this.label,
    required this.addressLine1,
    required this.addressLine2,
    required this.city,
    required this.state,
    required this.pincode,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.isDefault,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory ConnectorProjectAddress.fromJson(Map<String, dynamic> json) {
    return ConnectorProjectAddress(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      label: json['label'] ?? '',
      addressLine1: json['addressLine1'] ?? '',
      addressLine2: json['addressLine2'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      pincode: json['pincode'] ?? '',
      country: json['country'] ?? '',
      latitude: json['latitude'] ?? '',
      longitude: json['longitude'] ?? '',
      isDefault: json['isDefault'] ?? false,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      deletedAt: json['deletedAt'],
    );
  }

  factory ConnectorProjectAddress.fromAddress(Address addr) {
    return ConnectorProjectAddress(
      id: addr.id ?? '',
      userId: addr.userId ?? '',
      label: addr.addressType ?? '',
      addressLine1: addr.addressLine1 ?? '',
      addressLine2: addr.addressLine2 ?? '',
      city: addr.city ?? '',
      state: addr.state ?? '',
      pincode: addr.pinCode ?? '',
      country: addr.country ?? '',
      latitude: addr.latitude ?? '',
      longitude: addr.longitude ?? '',
      isDefault: addr.isDefault ?? false,
      createdAt: addr.createdAt?.toIso8601String() ?? '',
      updatedAt: addr.updatedAt?.toIso8601String() ?? '',
    );
  }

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

  String get fullAddress {
    final parts = [
      addressLine1,
      addressLine2,
      city,
      state,
      pincode,
      country,
    ].where((p) => p.isNotEmpty).toList();
    return parts.join(', ');
  }
}

// ─── ProjectFile ──────────────────────────────────────────────────────────────

class ProjectFile {
  final String key;
  final String url;
  final int size;
  final String contentType;
  final String originalName;

  ProjectFile({
    required this.key,
    required this.url,
    required this.size,
    required this.contentType,
    required this.originalName,
  });

  factory ProjectFile.fromJson(Map<String, dynamic> json) {
    return ProjectFile(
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

  /// Returns true if this file is a video (not displayable as an image).
  bool get isVideo => contentType.startsWith('video/');
}
