class AddressModel {
  bool? success;
  Data? data;

  AddressModel({this.success, this.data});

  factory AddressModel.fromJson(Map<String, dynamic> json) => AddressModel(
    success: json["success"],
    data: json["data"] != null
        ? Data.fromJson(json["data"])
        : (json["addresses"] != null ? Data.fromJson(json) : null),
  );

  Map<String, dynamic> toJson() => {"success": success, "data": data?.toJson()};
}

class Data {
  List<Address>? addresses;
  int? count;

  Data({this.addresses, this.count});

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    addresses: json["addresses"] == null
        ? []
        : List<Address>.from(json["addresses"]!.map((x) => Address.fromJson(x))),
    count: json["count"],
  );

  Map<String, dynamic> toJson() => {
    "addresses": addresses == null ? [] : List<dynamic>.from(addresses!.map((x) => x.toJson())),
    "count": count,
  };
}

class Address {
  String? id;
  String? userId;
  String? addressLine1;
  String? addressLine2;
  String? landmark;
  String? city;
  String? state;
  String? country;
  String? pinCode;
  String? latitude;
  String? longitude;
  bool? isDefault;
  String? addressType;
  DateTime? createdAt;
  DateTime? updatedAt;

  Address({
    this.id,
    this.userId,
    this.addressLine1,
    this.addressLine2,
    this.landmark,
    this.city,
    this.state,
    this.pinCode,
    this.latitude,
    this.longitude,
    this.isDefault,
    this.addressType,
    this.country,
    this.createdAt,
    this.updatedAt,
  });

  factory Address.fromJson(Map<String, dynamic> json) => Address(
    id: json["id"]?.toString(),
    userId: json["userId"]?.toString() ?? json["user_id"]?.toString(),
    addressLine1: json["addressLine1"] ?? json["address_line1"],
    addressLine2: json["addressLine2"] ?? json["address_line2"],
    landmark: json["landmark"],
    city: json["city"],
    state: json["state"],
    pinCode: json["pincode"] ?? json["pin_code"],
    latitude: json["latitude"]?.toString(),
    longitude: json["longitude"]?.toString(),
    country: json["country"],
    isDefault: json["isDefault"] ?? json["is_default"],
    addressType: json["addressType"] ?? json["address_type"],
    createdAt: json["createdAt"] == null
        ? (json["created_at"] == null ? null : DateTime.parse(json["created_at"]))
        : DateTime.parse(json["createdAt"]),
    updatedAt: json["updatedAt"] == null
        ? (json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]))
        : DateTime.parse(json["updatedAt"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "userId": userId,
    "addressLine1": addressLine1,
    "addressLine2": addressLine2,
    "landmark": landmark,
    "city": city,
    "state": state,
    "pincode": pinCode,
    "latitude": latitude,
    "country": country,
    "longitude": longitude,
    "isDefault": isDefault,
    "addressType": addressType,
    "createdAt": createdAt?.toIso8601String(),
    "updatedAt": updatedAt?.toIso8601String(),
  };

  String get fullAddress {
    final parts = [
        addressLine1 ?? '',
        addressLine2 ?? '',
        city ?? '',
        state ?? '',
        pinCode ?? '',
        country ?? '',
    ].where((p) => p.isNotEmpty).toList();
    return parts.join(', ');
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Address && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
