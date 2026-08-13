import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/hierarchy_model.dart';
export 'hierarchy_model.dart';

class SubCategoryResponse {
  final bool success;
  final List<SubCategory> data;

  SubCategoryResponse({required this.success, required this.data});

  factory SubCategoryResponse.fromJson(Map<String, dynamic> json) {
    return SubCategoryResponse(
      success: json['success'] ?? false,
      data: json['data'] != null
          ? List<SubCategory>.from((json['data'] as List).map((x) => SubCategory.fromJson(x)))
          : [],
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'data': data.map((x) => x.toJson()).toList(),
  };
}
