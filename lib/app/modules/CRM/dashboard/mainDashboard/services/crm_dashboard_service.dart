import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/CRM/dashboard/mainDashboard/model/dashboard_model.dart';
import 'package:construction_technect/app/modules/CRM/dashboard/mainDashboard/model/leads_model.dart';

class CRMDashboardService {
  final ApiManager _apiManager = ApiManager();

  Future<DashboardModel> getDashboard() async {
    try {
      const String url = APIConstants.crmDashboard;

      debugPrint('Calling API: $url (fetching all dashboard types)');
      final response = await _apiManager.get(url: url);
      debugPrint('Dashboard Response: $response');

      return DashboardModel.fromJson(response);
    } catch (e, st) {
      debugPrint('Error fetching dashboard: $e');
      debugPrint('StackTrace: $st');
      throw Exception('Error fetching dashboard: $e');
    }
  }

  Future<LeadsResponse> getLeads() async {
    try {
      const String url = APIConstants.crmLead;

      debugPrint('Calling API: $url (fetching all leads)');
      final response = await _apiManager.get(url: url);
      debugPrint('Leads Response: $response');

      return LeadsResponse.fromJson(response);
    } catch (e, st) {
      debugPrint('Error fetching leads: $e');
      debugPrint('StackTrace: $st');
      throw Exception('Error fetching leads: $e');
    }
  }
}
