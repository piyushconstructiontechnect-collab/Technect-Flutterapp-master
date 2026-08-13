import 'package:construction_technect/app/core/utils/common_fun.dart';

class UserModel {
  dynamic id;
  int? roleId;
  String? roleName;
  String? firstName;
  String? lastName;
  String? countryCode;
  String? phone; // Renamed from mobileNumber
  String? email;
  String? passwordHash;
  String? googleId;
  String? appleId;
  String? designation;
  String? referralCode;
  String? myReferralCode;
  bool? phoneVerified;
  bool? emailVerified;
  String? lastActiveProfileId;
  String? lastActiveProfileType;
  String? status;
  String? signupStatus;
  int? sessionVersion;
  String? createdAt;
  String? updatedAt;
  String? deletedAt;
  String? gst;
  String? image;
  String? marketPlace;
  String? marketPlaceRole;
  bool? isNotificationSend;

  UserModel({
    this.id,
    this.roleId,
    this.roleName,
    this.firstName,
    this.lastName,
    this.countryCode,
    this.phone,
    this.email,
    this.passwordHash,
    this.googleId,
    this.appleId,
    this.designation,
    this.referralCode,
    this.myReferralCode,
    this.phoneVerified,
    this.emailVerified,
    this.lastActiveProfileId,
    this.lastActiveProfileType,
    this.status,
    this.signupStatus,
    this.sessionVersion,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.gst,
    this.image,
    this.marketPlace,
    this.marketPlaceRole,
    this.isNotificationSend,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json["id"],
    roleId: json["roleId"],
    roleName: json["roleName"],
    firstName: json["firstName"],
    lastName: json["lastName"],
    countryCode: json["countryCode"],
    phone: json["phone"] ?? json["mobileNumber"],
    email: json["email"],
    passwordHash: json["passwordHash"],
    googleId: json["googleId"],
    appleId: json["appleId"],
    designation: json["designation"],
    referralCode: json["referralCode"],
    myReferralCode: json["myReferralCode"],
    phoneVerified: json["phoneVerified"],
    emailVerified: json["emailVerified"],
    lastActiveProfileId: json["lastActiveProfileId"],
    lastActiveProfileType: json["lastActiveProfileType"],
    status: json["status"],
    signupStatus: json["signupStatus"],
    sessionVersion: json["sessionVersion"],
    createdAt: json["createdAt"],
    updatedAt: json["updatedAt"],
    deletedAt: json["deletedAt"],
    gst: json["gstNumber"],
    image: parseImageUrl(json["image"] ?? json["profileImage"]),
    isNotificationSend: json["isNotificationSend"],
    marketPlace: json["marketPlace"],
    marketPlaceRole: json["marketPlaceRole"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "roleId": roleId,
    "roleName": roleName,
    "firstName": firstName,
    "lastName": lastName,
    "countryCode": countryCode,
    "phone": phone,
    "mobileNumber": phone,
    "email": email,
    "passwordHash": passwordHash,
    "googleId": googleId,
    "appleId": appleId,
    "designation": designation,
    "referralCode": referralCode,
    "myReferralCode": myReferralCode,
    "phoneVerified": phoneVerified,
    "emailVerified": emailVerified,
    "lastActiveProfileId": lastActiveProfileId,
    "lastActiveProfileType": lastActiveProfileType,
    "status": status,
    "signupStatus": signupStatus,
    "sessionVersion": sessionVersion,
    "createdAt": createdAt,
    "updatedAt": updatedAt,
    "deletedAt": deletedAt,
    "profileImage": image,
    "gstNumber": gst,
    "isNotificationSend": isNotificationSend,
    "marketPlace": marketPlace,
    "marketPlaceRole": marketPlaceRole,
  };

  // Helper method to get full name
  String get fullName => '${firstName ?? ''} ${lastName ?? ''}'.trim();
}
