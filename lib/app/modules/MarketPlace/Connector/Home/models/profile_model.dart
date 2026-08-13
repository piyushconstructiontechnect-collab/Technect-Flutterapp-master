import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/model/complete_signup_model.dart';

class ProfileModel {
  bool? success;
  String? message;
  UserMainModel? user;
  MerchantProfileM? merchantProfile;
  ConnectorProfileM? connectorProfile;

  ProfileModel({
    this.success,
    this.message,
    this.user,
    this.merchantProfile,
    this.connectorProfile,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> data =
        (json.containsKey('data') && json['data'] is Map<String, dynamic>)
        ? json['data']
        : json;

    return ProfileModel(
      success: json['success'],
      message: json['message'],
      user: data['user'] != null ? UserMainModel.fromJson(data['user']) : null,
      merchantProfile: (data['merchantProfile'] != null || data['merchant'] != null)
          ? MerchantProfileM.fromJson(data['merchantProfile'] ?? data['merchant'])
          : null,
      connectorProfile: (data['connectorProfile'] != null || data['connector'] != null)
          ? ConnectorProfileM.fromJson(data['connectorProfile'] ?? data['connector'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'user': user?.toJson(),
      'merchantProfile': merchantProfile?.toJson(),
      'connectorProfile': connectorProfile?.toJson(),
    };
  }

  static String? _parseString(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }
}

class MerchantProfileM {
  final dynamic id;
  final String? ownerUserId;
  final String? verificationId;
  final String? verificationType;
  final String? gstinHash;
  final dynamic verificationDetails;
  final String? verifiedAt;
  final String? businessName;
  final String? businessType;
  final String? businessWebsite;
  final String? businessEmail;
  final dynamic businessPhone;
  final dynamic alternateBusinessPhone;
  final dynamic yearOfEstablish;
  final dynamic logo;
  final String? businessAddress;
  final dynamic businessHours;
  final dynamic certifications;
  final dynamic pocDetails;
  final String? profileStatus;
  final bool? isProfileComplete;
  final int? version;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;

  MerchantProfileM({
    this.id,
    this.ownerUserId,
    this.verificationId,
    this.verificationType,
    this.gstinHash,
    this.verificationDetails,
    this.verifiedAt,
    this.businessName,
    this.businessType,
    this.businessWebsite,
    this.businessEmail,
    this.businessPhone,
    this.alternateBusinessPhone,
    this.yearOfEstablish,
    this.logo,
    this.businessAddress,
    this.businessHours,
    this.certifications,
    this.pocDetails,
    this.profileStatus,
    this.isProfileComplete,
    this.version,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory MerchantProfileM.fromJson(Map<String, dynamic> json) {
    return MerchantProfileM(
      id: json['id'],
      ownerUserId: json['ownerUserId'],
      verificationId: json['verificationId'],
      verificationType: json['verificationType'],
      gstinHash: json['gstinHash'],
      verificationDetails: json['verificationDetails'],
      verifiedAt: ProfileModel._parseString(json['verifiedAt']),
      businessName: ProfileModel._parseString(json['businessName']),
      businessType: ProfileModel._parseString(json['businessType']),
      businessWebsite: ProfileModel._parseString(json['businessWebsite']),
      businessEmail: ProfileModel._parseString(json['businessEmail']),
      businessPhone: ProfileModel._parseString(json['businessPhone']),
      alternateBusinessPhone: ProfileModel._parseString(
        json['alternateBusinessPhone'],
      ),
      yearOfEstablish: ProfileModel._parseString(json['yearOfEstablish']),
      logo: json['logo'] is Map
          ? json['logo']['url']
          : ProfileModel._parseString(json['logo']),
      businessAddress: ProfileModel._parseString(json['businessAddress']),
      businessHours: json['businessHours'],
      certifications: json['certifications'],
      pocDetails: json['pocDetails'],
      profileStatus: json['profileStatus'],
      isProfileComplete: json['isProfileComplete'],
      version: json['version'],
      createdAt: ProfileModel._parseString(json['createdAt']),
      updatedAt: ProfileModel._parseString(json['updatedAt']),
      deletedAt: ProfileModel._parseString(json['deletedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ownerUserId': ownerUserId,
      'verificationId': verificationId,
      'verificationType': verificationType,
      'gstinHash': gstinHash,
      'verificationDetails': verificationDetails,
      'verifiedAt': verifiedAt,
      'businessName': businessName,
      'businessType': businessType,
      'businessWebsite': businessWebsite,
      'businessEmail': businessEmail,
      'businessPhone': businessPhone,
      'alternateBusinessPhone': alternateBusinessPhone,
      'yearOfEstablish': yearOfEstablish,
      'logo': logo,
      'businessAddress': businessAddress,
      'businessHours': businessHours,
      'certifications': certifications,
      'pocDetails': pocDetails,
      'profileStatus': profileStatus,
      'isProfileComplete': isProfileComplete,
      'version': version,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'deletedAt': deletedAt,
    };
  }
}

class ConnectorProfileM {
  final dynamic id;
  final String? ownerUserId;
  final String? verificationId;
  final String? verificationType;
  final String? aadhaarHash;
  final String? aadhaarNumber;
  final String? panNumber;
  final dynamic verificationDetails;
  final String? verifiedAt;
  final dynamic pocDetails;
  final dynamic certifications;
  final String? profileStatus;
  final bool? isProfileComplete;
  final int? version;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;
  final dynamic profileCompletionPercentage;
  final OwnerM? owner;

  ConnectorProfileM({
    this.id,
    this.ownerUserId,
    this.verificationId,
    this.verificationType,
    this.aadhaarHash,
    this.aadhaarNumber,
    this.panNumber,
    this.verificationDetails,
    this.verifiedAt,
    this.pocDetails,
    this.certifications,
    this.profileStatus,
    this.isProfileComplete,
    this.profileCompletionPercentage,
    this.version,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.owner,
  });

  factory ConnectorProfileM.fromJson(Map<String, dynamic> json) {
    return ConnectorProfileM(
      id: json['id'],
      ownerUserId: json['ownerUserId'],
      verificationId: json['verificationId'],
      verificationType: json['verificationType'],
      aadhaarHash: json['aadhaarHash'],
      aadhaarNumber: json['aadhaarNumber'],
      panNumber: json['panNumber'],
      verificationDetails: json['verificationDetails'],
      verifiedAt: ProfileModel._parseString(json['verifiedAt']),
      pocDetails: json['pocDetails'],
      certifications: json['certifications'],
      profileStatus: json['profileStatus'],
      isProfileComplete: json['isProfileComplete'],
      profileCompletionPercentage:
          json['profileCompletionPercentage'] ??
          json['profile_completion_percentage'],
      version: json['version'],
      createdAt: ProfileModel._parseString(json['createdAt']),
      updatedAt: ProfileModel._parseString(json['updatedAt']),
      deletedAt: ProfileModel._parseString(json['deletedAt']),
      owner: json['owner'] != null ? OwnerM.fromJson(json['owner']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ownerUserId': ownerUserId,
      'verificationId': verificationId,
      'verificationType': verificationType,
      'aadhaarHash': aadhaarHash,
      'aadhaarNumber': aadhaarNumber,
      'panNumber': panNumber,
      'verificationDetails': verificationDetails,
      'verifiedAt': verifiedAt,
      'pocDetails': pocDetails,
      'certifications': certifications,
      'profileStatus': profileStatus,
      'isProfileComplete': isProfileComplete,
      'profileCompletionPercentage': profileCompletionPercentage,
      'version': version,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'deletedAt': deletedAt,
      'owner': owner?.toJson(),
    };
  }
}

class OwnerM {
  final CFileModel? image;
  final String? firstName;
  final String? lastName;
  final String? designation;

  OwnerM({this.image, this.firstName, this.lastName, this.designation});

  factory OwnerM.fromJson(Map<String, dynamic> json) {
    return OwnerM(
      image: json['image'] != null && json['image'] is Map
          ? CFileModel.fromJson(Map<String, dynamic>.from(json['image']))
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
