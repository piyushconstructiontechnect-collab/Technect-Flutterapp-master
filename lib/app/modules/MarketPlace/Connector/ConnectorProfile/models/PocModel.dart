class PocModel {
  final bool? success;
  final Connector? connector;

  PocModel({this.success, this.connector});

  factory PocModel.fromJson(Map<String, dynamic> json) {
    // 1. Dig into 'data' if it exists
    final rawData = (json.containsKey('data') && json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;

    // 2. Identify the connector object (can be under 'connector' or 'connectorProfile')
    final connectorData = rawData['connector'] ?? rawData['connectorProfile'];

    return PocModel(
      success: json['success'] ?? rawData['success'],
      connector: connectorData == null ? null : Connector.fromJson(connectorData),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'connector': connector?.toJson(),
    };
  }
}

class Connector {
  final String? id;
  final String? ownerUserId;
  final String? verificationId;
  final String? verificationType;
  final String? aadhaarHash;
  final VerificationDetails? verificationDetails;
  final DateTime? verifiedAt;
  final PocDetails? pocDetails;
  final List<dynamic>? certifications;
  final String? profileStatus;
  final int? version;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  Connector({
    this.id,
    this.ownerUserId,
    this.verificationId,
    this.verificationType,
    this.aadhaarHash,
    this.verificationDetails,
    this.verifiedAt,
    this.pocDetails,
    this.certifications,
    this.profileStatus,
    this.version,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory Connector.fromJson(Map<String, dynamic> json) {
    return Connector(
      id: json['id'],
      ownerUserId: json['ownerUserId'],
      verificationId: json['verificationId'],
      verificationType: json['verificationType'],
      aadhaarHash: json['aadhaarHash'],
      verificationDetails: json['verificationDetails'] == null
          ? null
          : VerificationDetails.fromJson(json['verificationDetails']),
      verifiedAt: json['verifiedAt'] == null
          ? null
          : DateTime.parse(json['verifiedAt']),
      pocDetails: json['pocDetails'] == null
          ? null
          : PocDetails.fromJson(json['pocDetails']),
      certifications: json['certifications'],
      profileStatus: json['profileStatus'],
      version: json['version'],
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt']),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt']),
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ownerUserId': ownerUserId,
      'verificationId': verificationId,
      'verificationType': verificationType,
      'aadhaarHash': aadhaarHash,
      'verificationDetails': verificationDetails?.toJson(),
      'verifiedAt': verifiedAt?.toIso8601String(),
      'pocDetails': pocDetails?.toJson(),
      'certifications': certifications,
      'profileStatus': profileStatus,
      'version': version,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'deletedAt': deletedAt?.toIso8601String(),
    };
  }
}

class VerificationDetails {
  final String? aadharNumber;
  final String? name;
  final String? dateOfBirth;
  final String? address;
  final String? status;
  final String? gender;

  VerificationDetails({
    this.aadharNumber,
    this.name,
    this.dateOfBirth,
    this.address,
    this.status,
    this.gender,
  });

  factory VerificationDetails.fromJson(Map<String, dynamic> json) {
    return VerificationDetails(
      aadharNumber: json['aadharNumber'],
      name: json['name'],
      dateOfBirth: json['dateOfBirth'],
      address: json['address'],
      status: json['status'],
      gender: json['gender'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'aadharNumber': aadharNumber,
      'name': name,
      'dateOfBirth': dateOfBirth,
      'address': address,
      'status': status,
      'gender': gender,
    };
  }
}

class PocDetails {
  final String? pocName;
  final String? pocDesignation;
  final String? pocPhone;
  final String? pocAlternatePhone;
  final String? pocEmail;

  PocDetails({
    this.pocName,
    this.pocDesignation,
    this.pocPhone,
    this.pocAlternatePhone,
    this.pocEmail,
  });

  factory PocDetails.fromJson(Map<String, dynamic> json) {
    return PocDetails(
      pocName: json['pocName'],
      pocDesignation: json['pocDesignation'],
      pocPhone: json['pocPhone'],
      pocAlternatePhone: json['pocAlternatePhone'],
      pocEmail: json['pocEmail'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pocName': pocName,
      'pocDesignation': pocDesignation,
      'pocPhone': pocPhone,
      'pocAlternatePhone': pocAlternatePhone,
      'pocEmail': pocEmail,
    };
  }
}
