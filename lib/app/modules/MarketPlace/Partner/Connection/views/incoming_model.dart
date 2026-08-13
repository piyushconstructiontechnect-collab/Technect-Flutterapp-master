class IncomingConnectionsResponse {
  final bool success;
  final List<IncomingConnection> connections;

  IncomingConnectionsResponse({
    required this.success,
    required this.connections,
  });

  factory IncomingConnectionsResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>?;
    final List<dynamic>? directConnections =
        json['connections'] as List<dynamic>?;
    final List<dynamic>? nestedConnections =
        data?['incomingConnections'] as List<dynamic>?;

    return IncomingConnectionsResponse(
      success: json['success'] ?? false,
      connections: (directConnections ?? nestedConnections ?? [])
          .map((e) => IncomingConnection.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class IncomingConnection {
  final String id;
  final String connectorProfileId;
  final ConnectorProfile? connectorProfile;
  final MerchantProfile? merchantProfile;
  final String merchantProfileId;
  final String requestedByProfileType;
  final String requestedByProfileId;
  final String requestedByUserId;
  final String status;
  final DateTime? requestedAt;
  final DateTime? respondedAt;
  final String? respondedByUserId;
  final DateTime? updatedAt;

  String get type => requestedByProfileType;

  IncomingConnection({
    required this.id,
    required this.connectorProfileId,
    this.connectorProfile,
    this.merchantProfile,
    required this.merchantProfileId,
    required this.requestedByProfileType,
    required this.requestedByProfileId,
    required this.requestedByUserId,
    required this.status,
    this.requestedAt,
    this.respondedAt,
    this.respondedByUserId,
    this.updatedAt,
  });

  factory IncomingConnection.fromJson(Map<String, dynamic> json) {
    return IncomingConnection(
      id: json['id'] ?? '',
      connectorProfileId: json['connectorProfileId'] ?? '',
      connectorProfile: json['connectorProfile'] != null
          ? ConnectorProfile.fromJson(
              json['connectorProfile'] as Map<String, dynamic>,
            )
          : null,
      merchantProfile: json['merchantProfile'] != null
          ? MerchantProfile.fromJson(
              json['merchantProfile'] as Map<String, dynamic>,
            )
          : null,
      merchantProfileId: json['merchantProfileId'] ?? '',
      requestedByProfileType: json['requestedByProfileType'] ?? '',
      requestedByProfileId: json['requestedByProfileId'] ?? '',
      requestedByUserId: json['requestedByUserId'] ?? '',
      status: json['status'] ?? '',
      requestedAt: json['requestedAt'] != null
          ? DateTime.tryParse(json['requestedAt'])
          : null,
      respondedAt: json['respondedAt'] != null
          ? DateTime.tryParse(json['respondedAt'])
          : null,
      respondedByUserId: json['respondedByUserId'],
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
    );
  }
}

class ConnectorProfile {
  final String id;
  final String? ownerUserId;
  final String? verificationId;
  final String? verificationType;
  final String? aadhaarHash;
  final VerificationDetails? verificationDetails;
  final DateTime? verifiedAt;
  final PocDetails? pocDetails;
  final dynamic certifications;
  final String? profileStatus;
  final int? version;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;
  final Logo? logo;
  final Owner? owner;

  ConnectorProfile({
    required this.id,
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
    this.logo,
    this.owner,
  });

  factory ConnectorProfile.fromJson(Map<String, dynamic> json) {
    return ConnectorProfile(
      id: json['id'] ?? '',
      ownerUserId: json['ownerUserId'],
      verificationId: json['verificationId'],
      verificationType: json['verificationType'],
      aadhaarHash: json['aadhaarHash'],
      verificationDetails: json['verificationDetails'] != null
          ? VerificationDetails.fromJson(
              json['verificationDetails'] as Map<String, dynamic>,
            )
          : null,
      verifiedAt: json['verifiedAt'] != null
          ? DateTime.tryParse(json['verifiedAt'])
          : null,
      pocDetails: json['pocDetails'] != null
          ? PocDetails.fromJson(json['pocDetails'] as Map<String, dynamic>)
          : null,
      certifications: json['certifications'],
      profileStatus: json['profileStatus'],
      version: json['version'] is int
          ? json['version']
          : int.tryParse(json['version']?.toString() ?? ''),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
      deletedAt: json['deletedAt'] != null
          ? DateTime.tryParse(json['deletedAt'])
          : null,
      logo: json['logo'] != null ? Logo.fromJson(json['logo']) : null,
      owner: json['owner'] != null ? Owner.fromJson(json['owner']) : null,
    );
  }
}

class Owner {
  final Logo? image;
  final String? firstName;
  final String? lastName;
  final String? designation;

  Owner({this.image, this.firstName, this.lastName, this.designation});

  String? get profilePicture => image?.url;

  factory Owner.fromJson(Map<String, dynamic> json) {
    return Owner(
      image: json['image'] != null && json['image'] is Map
          ? Logo.fromJson(Map<String, dynamic>.from(json['image']))
          : null,
      firstName: json['firstName'],
      lastName: json['lastName'],
      designation: json['designation'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'image': image?.toJson(),
      'firstName': firstName,
      'lastName': lastName,
      'designation': designation,
    };
  }
}

class VerificationDetails {
  final String? name;
  final String? gender;
  final String? status;
  final String? address;
  final String? dateOfBirth;
  final String? aadharNumber;

  VerificationDetails({
    this.name,
    this.gender,
    this.status,
    this.address,
    this.dateOfBirth,
    this.aadharNumber,
  });

  factory VerificationDetails.fromJson(Map<String, dynamic> json) {
    return VerificationDetails(
      name: json['name'],
      gender: json['gender'],
      status: json['status'],
      address: json['address'],
      dateOfBirth: json['dateOfBirth'],
      aadharNumber: json['aadharNumber'],
    );
  }
}

class PocDetails {
  final String? pocName;
  final String? pocEmail;
  final String? pocPhone;
  final String? pocDesignation;
  final String? pocAlternatePhone;

  PocDetails({
    this.pocName,
    this.pocEmail,
    this.pocPhone,
    this.pocDesignation,
    this.pocAlternatePhone,
  });

  factory PocDetails.fromJson(Map<String, dynamic> json) {
    return PocDetails(
      pocName: json['pocName'],
      pocEmail: json['pocEmail'],
      pocPhone: json['pocPhone'],
      pocDesignation: json['pocDesignation'],
      pocAlternatePhone: json['pocAlternatePhone'],
    );
  }
}

class Logo {
  final String? key;
  final String? url;
  final int? size;
  final String? contentType;
  final String? originalName;

  Logo({this.key, this.url, this.size, this.contentType, this.originalName});

  factory Logo.fromJson(Map<String, dynamic> json) {
    return Logo(
      key: json['key'],
      url: json['url'],
      size: json['size'] is int
          ? json['size']
          : int.tryParse(json['size']?.toString() ?? ''),
      contentType: json['contentType'],
      originalName: json['originalName'],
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

class MerchantProfile {
  final String id;
  final Owner? owner;
  final String? businessName;

  MerchantProfile({
    required this.id,
    this.owner,
    this.businessName,
  });

  factory MerchantProfile.fromJson(Map<String, dynamic> json) {
    return MerchantProfile(
      id: json['id'] ?? '',
      owner: json['owner'] != null ? Owner.fromJson(json['owner']) : null,
      businessName: json['businessName'],
    );
  }
}
