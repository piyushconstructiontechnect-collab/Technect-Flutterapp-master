import 'package:construction_technect/app/core/apiManager/api_manager.dart';

class PrivacyPolicyService {
  final ApiManager _apiManager = ApiManager();

  Future<dynamic> getPrivacyPolicy() async {
    try {
      final response = await _apiManager.get(
        url: "/v1/api/platform/legal/privacy",
      // change if token required
      );

      return response;
    } catch (e, st) {
      throw Exception('Error in getPrivacyPolicy: $e , $st');
    }
  }
}