class SessionModel {
  bool? success;
  String? message;
  List<SessionData>? data;

  SessionModel({this.success, this.message, this.data});

  SessionModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    if (json['data'] != null) {
      data = <SessionData>[];
      json['data'].forEach((v) {
        data!.add(SessionData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class SessionData {
  String? id;
  String? deviceType;
  String? deviceName;
  String? location;
  String? ipAddress;
  String? loginTime;
  bool? isCurrentDevice;

  SessionData({
    this.id,
    this.deviceType,
    this.deviceName,
    this.location,
    this.ipAddress,
    this.loginTime,
    this.isCurrentDevice,
  });

  SessionData.fromJson(Map<String, dynamic> json) {
    id = json['id']?.toString();
    deviceType = json['deviceType'];
    deviceName = json['deviceName'];
    location = json['location'];
    ipAddress = json['ipAddress'];
    loginTime = json['loginTime'];
    isCurrentDevice = json['isCurrentDevice'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['deviceType'] = deviceType;
    data['deviceName'] = deviceName;
    data['location'] = location;
    data['ipAddress'] = ipAddress;
    data['loginTime'] = loginTime;
    data['isCurrentDevice'] = isCurrentDevice;
    return data;
  }
}
