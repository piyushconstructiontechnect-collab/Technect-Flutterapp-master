class EmailActivityModel {
  bool? success;
  String? message;
  List<EmailActivityData>? data;

  EmailActivityModel({this.success, this.message, this.data});

  EmailActivityModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    if (json['data'] != null) {
      data = <EmailActivityData>[];
      json['data'].forEach((v) {
        data!.add(EmailActivityData.fromJson(v));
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

class EmailActivityData {
  String? id;
  String? subject;
  String? description;
  String? timestamp;
  String? device;
  String? location;
  String? ipAddress;

  EmailActivityData({
    this.id,
    this.subject,
    this.description,
    this.timestamp,
    this.device,
    this.location,
    this.ipAddress,
  });

  EmailActivityData.fromJson(Map<String, dynamic> json) {
    id = json['id']?.toString();
    subject = json['subject'] ?? json['title'];
    description = json['description'] ?? json['desc'];
    timestamp = json['timestamp'] ?? json['loginTime'];
    device = json['device'];
    location = json['location'];
    ipAddress = json['ipAddress'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['subject'] = subject;
    data['description'] = description;
    data['timestamp'] = timestamp;
    data['device'] = device;
    data['location'] = location;
    data['ipAddress'] = ipAddress;
    return data;
  }
}
