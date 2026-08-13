import 'package:construction_technect/app/core/utils/common_fun.dart';

class CompleteSignUpModel {
  CompleteSignUpModel({
    this.success,
    this.message,
    this.user,
    // this.merchantProfile,
    //this.connectorProfile,
    this.token,
    this.tokenType,
  });

  bool? success;
  String? message;
  UserMainModel? user;
  //MerchantProfile? merchantProfile;
  //ConnectorProfile? connectorProfile;
  String? token;
  String? tokenType;

  factory CompleteSignUpModel.fromJson(Map<String, dynamic> json) {
    return CompleteSignUpModel(
      success: json["success"],
      message: json["message"],
      user: json["user"] == null ? null : UserMainModel.fromJson(json["user"]),
      /* merchantProfile: json["merchantProfile"] == null
          ? null
          : MerchantProfile.fromJson(json["merchantProfile"]),
      connectorProfile: json["connectorProfile"] == null
          ? null
          : ConnectorProfile.fromJson(json["connectorProfile"]), */
      token: json["token"],
      tokenType: json["tokenType"],
    );
  }

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "user": user?.toJson(),
    // "merchantProfile": merchantProfile?.toJson(),
    // "connectorProfile": connectorProfile?.toJson(),
    "token": token,
    "tokenType": tokenType,
  };
}

/*class ConnectorProfile {
  ConnectorProfile({
    this.id,
    this.ownerUserId,
    this.verificationId,
    this.verificationType,
    this.verificationDetails,
    this.verifiedAt,
    this.profileStatus,
  });

  String? id;
  String? ownerUserId;
  String? verificationId;
  String? verificationType;
  ConnectorProfileVerificationDetails? verificationDetails;
  DateTime? verifiedAt;
  String? profileStatus;

  factory ConnectorProfile.fromJson(Map<String, dynamic> json) {
    return ConnectorProfile(
      id: json["id"],
      ownerUserId: json["ownerUserId"],
      verificationId: json["verificationId"],
      verificationType: json["verificationType"],
      verificationDetails: json["verificationDetails"] == null
          ? null
          : ConnectorProfileVerificationDetails.fromJson(
              json["verificationDetails"],
            ),
      verifiedAt: DateTime.tryParse(json["verifiedAt"] ?? ""),
      profileStatus: json["profileStatus"],
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "ownerUserId": ownerUserId,
    "verificationId": verificationId,
    "verificationType": verificationType,
    "verificationDetails": verificationDetails?.toJson(),
    "verifiedAt": verifiedAt?.toIso8601String(),
    "profileStatus": profileStatus,
  };
}

class ConnectorProfileVerificationDetails {
  ConnectorProfileVerificationDetails({
    this.aadharNumber,
    this.name,
    this.dateOfBirth,
    this.address,
    this.status,
    this.gender,
  });

  String? aadharNumber;
  String? name;
  String? dateOfBirth;
  String? address;
  String? status;
  String? gender;

  factory ConnectorProfileVerificationDetails.fromJson(
    Map<String, dynamic> json,
  ) {
    return ConnectorProfileVerificationDetails(
      aadharNumber: json["aadharNumber"],
      name: json["name"],
      dateOfBirth: json["dateOfBirth"],
      address: json["address"],
      status: json["status"],
      gender: json["gender"],
    );
  }

  Map<String, dynamic> toJson() => {
    "aadharNumber": aadharNumber,
    "name": name,
    "dateOfBirth": dateOfBirth,
    "address": address,
    "status": status,
    "gender": gender,
  };
}

class MerchantProfile {
  MerchantProfile({
    this.id,
    this.ownerUserId,
    this.verificationId,
    this.verificationType,
    this.verificationDetails,
    this.verifiedAt,
    this.profileStatus,
  });

  String? id;
  String? ownerUserId;
  String? verificationId;
  String? verificationType;
  MerchantProfileVerificationDetails? verificationDetails;
  DateTime? verifiedAt;
  String? profileStatus;

  factory MerchantProfile.fromJson(Map<String, dynamic> json) {
    return MerchantProfile(
      id: json["id"],
      ownerUserId: json["ownerUserId"],
      verificationId: json["verificationId"],
      verificationType: json["verificationType"],
      verificationDetails: json["verificationDetails"] == null
          ? null
          : MerchantProfileVerificationDetails.fromJson(
              json["verificationDetails"],
            ),
      verifiedAt: DateTime.tryParse(json["verifiedAt"] ?? ""),
      profileStatus: json["profileStatus"],
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "ownerUserId": ownerUserId,
    "verificationId": verificationId,
    "verificationType": verificationType,
    "verificationDetails": verificationDetails?.toJson(),
    "verifiedAt": verifiedAt?.toIso8601String(),
    "profileStatus": profileStatus,
  };
} */

class CFileModel {
  String? key;
  String? url;
  int? size;
  String? contentType;
  String? originalName;

  CFileModel({this.key, this.url, this.size, this.contentType, this.originalName});

  factory CFileModel.fromJson(Map<String, dynamic> json) => CFileModel(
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

// Removed _parseImageUrl in favor of parseImageUrl from common_fun.dart

class UserMainModel {
  final String? id;
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? countryCode;
  final String? email;
  final String? lastActiveProfileType;
  final String? lastActiveProfileId;
  final Address? address;
  final String? referralCode;
  final String? myReferralCode;
  final String? fcmToken;
  final String? deviceType;
  final String? googleId;
  final String? appleId;
  final String? designation;
  final bool? phoneVerified;
  final bool? emailVerified;
  final String? status;
  final String? signupStatus;
  final int? sessionVersion;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;
  final String? gst;
  final String? image;
  final CFileModel? imageFile;
  final String? roleName;
  bool? isNotificationSend;

  UserMainModel({
    this.id,
    this.firstName,
    this.lastName,
    this.phone,
    this.countryCode,
    this.email,
    this.lastActiveProfileType,
    this.lastActiveProfileId,
    this.address,
    this.referralCode,
    this.myReferralCode,
    this.fcmToken,
    this.deviceType,
    this.googleId,
    this.appleId,
    this.designation,
    this.phoneVerified,
    this.emailVerified,
    this.status,
    this.signupStatus,
    this.sessionVersion,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.gst,
    this.image,
    this.imageFile,
    this.roleName,
    this.isNotificationSend,
  });

  factory UserMainModel.fromJson(Map<String, dynamic> json) {
    return UserMainModel(
      id: json["id"]?.toString(),
      firstName: json["firstName"]?.toString(),
      lastName: json["lastName"]?.toString(),
      phone: (json["phone"] ?? json["mobileNumber"])?.toString(),
      countryCode: json["countryCode"]?.toString(),
      email: json["email"]?.toString(),
      lastActiveProfileType: json["lastActiveProfileType"]?.toString(),
      lastActiveProfileId: json["lastActiveProfileId"]?.toString(),
      address: json["address"] != null
          ? Address.fromJson(Map<String, dynamic>.from(json["address"]))
          : null,
      referralCode: json["referralCode"]?.toString(),
      myReferralCode: json["myReferralCode"]?.toString(),
      fcmToken: json["fcmToken"]?.toString(),
      deviceType: json["deviceType"]?.toString(),
      googleId: json["googleId"]?.toString(),
      appleId: json["appleId"]?.toString(),
      designation: json["designation"]?.toString(),
      phoneVerified: json["phoneVerified"] is bool ? json["phoneVerified"] : null,
      emailVerified: json["emailVerified"] is bool ? json["emailVerified"] : null,
      status: json["status"]?.toString(),
      signupStatus: json["signupStatus"]?.toString(),
      sessionVersion: json["sessionVersion"] is int
          ? json["sessionVersion"]
          : int.tryParse(json["sessionVersion"]?.toString() ?? ""),
      createdAt: json["createdAt"]?.toString(),
      updatedAt: json["updatedAt"]?.toString(),
      deletedAt: json["deletedAt"]?.toString(),
      gst: json["gstNumber"]?.toString() ?? json["gst"]?.toString(),
      image: parseImageUrl(json["image"]) ?? json["profileImage"]?.toString(),
      imageFile: json["image"] != null && json["image"] is Map
          ? CFileModel.fromJson(Map<String, dynamic>.from(json["image"]))
          : null,
      roleName: json["roleName"]?.toString(),
      isNotificationSend: json["isNotificationSend"] is bool ? json["isNotificationSend"] : null,
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "firstName": firstName,
    "lastName": lastName,
    "phone": phone,
    "mobileNumber": phone,
    "countryCode": countryCode,
    "email": email,
    "lastActiveProfileType": lastActiveProfileType,
    "lastActiveProfileId": lastActiveProfileId,
    "address": address?.toJson(),
    "referralCode": referralCode,
    "myReferralCode": myReferralCode,
    "fcmToken": fcmToken,
    "deviceType": deviceType,
    "googleId": googleId,
    "appleId": appleId,
    "designation": designation,
    "phoneVerified": phoneVerified,
    "emailVerified": emailVerified,
    "status": status,
    "signupStatus": signupStatus,
    "sessionVersion": sessionVersion,
    "createdAt": createdAt,
    "updatedAt": updatedAt,
    "deletedAt": deletedAt,
    "gstNumber": gst,
    "profileImage": image,
    "image": imageFile?.toJson(),
    "roleName": roleName,
    "isNotificationSend": isNotificationSend,
  };
}

class Address {
  final double? latitude;
  final double? longitude;

  Address({this.latitude, this.longitude});

  // factory Address.fromJson(Map<String, dynamic> json) {
  //   return Address(latitude: json["latitude"], longitude: json["longitude"]);
  // }
  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      latitude: (json["latitude"] as num?)?.toDouble(),
      longitude: (json["longitude"] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {"latitude": latitude, "longitude": longitude};
}
