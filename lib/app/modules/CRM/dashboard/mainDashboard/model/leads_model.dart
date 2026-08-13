
class LeadsResponse {
  final bool success;
  final String message;
  final List<Lead> data;

  LeadsResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory LeadsResponse.fromJson(Map<String, dynamic> json) {
    return LeadsResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>?)
              ?.map((item) => Lead.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class Lead {
  final String id;
  final String leadId;
  final String merchantProfileId;
  final String source;
  final String moduleType;
  final bool isOutbound;
  final String status;
  final bool isCompany;
  final String customerName;
  final String? companyName;
  final String productName;
  final String location;
  final String distance;
  final String priority;
  final String createdAt;
  final String updatedAt;

  Lead({
    required this.id,
    required this.leadId,
    required this.merchantProfileId,
    required this.source,
    required this.moduleType,
    required this.isOutbound,
    required this.status,
    required this.isCompany,
    required this.customerName,
    this.companyName,
    required this.productName,
    required this.location,
    required this.distance,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Lead.fromJson(Map<String, dynamic> json) {
    return Lead(
      id: json['id']?.toString() ?? '',
      leadId: json['lead_id']?.toString() ?? '',
      merchantProfileId: json['merchant_profile_id']?.toString() ?? '',
      source: json['source']?.toString() ?? 'Unknown',
      moduleType: json['module_type']?.toString() ?? 'Unknown',
      isOutbound: json['is_outbound'] == true || json['isOutbound'] == true,
      status: json['status']?.toString() ?? 'Unknown',
      isCompany: json['is_company'] == true || json['isCompany'] == true,
      customerName: json['customer_name']?.toString() ?? '',
      companyName: json['company_name']?.toString(),
      productName: json['product_name']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      distance: json['distance']?.toString() ?? '',
      priority: json['priority']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lead_id': leadId,
      'merchant_profile_id': merchantProfileId,
      'source': source,
      'module_type': moduleType,
      'is_outbound': isOutbound,
      'status': status,
      'is_company': isCompany,
      'customer_name': customerName,
      'company_name': companyName,
      'product_name': productName,
      'location': location,
      'distance': distance,
      'priority': priority,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
