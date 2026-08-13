import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/CRM/lead/addLead/model/user_info_model.dart';

class AddLeadServices {
  final ApiManager _apiManager = ApiManager();

  Future<UserInfoModel> getIndoByNumber({String? number, String? countryCode}) async {
    try {
      final data = {"mobile_number": number, "country_code": countryCode};
      const String url = APIConstants.autoFill;
      debugPrint('Calling API: $url');
      final response = await _apiManager.get(url: url, params: data);
      debugPrint('Response: $response');

      return UserInfoModel.fromJson(response);
    } catch (e, st) {
      debugPrint('Error: $e');
      debugPrint('StackTrace: $st');
      throw Exception('Error fetching products: $e');
    }
  }

  Future<UserInfoModel> addManualLead({required Map<String, dynamic> data}) async {
    try {
      const String url = APIConstants.crmLeadManual;
      final Map<String, dynamic> body = data;

      final response = await _apiManager.postObject(url: url, body: body);

      return UserInfoModel.fromJson(response);
    } catch (e) {
      throw Exception('Error searching services: $e');
    }
  }

  Future<void> addLeadNote({required String leadId, required String note}) async {
    try {
      final String url = "${APIConstants.crmLead}/$leadId/notes";
      final Map<String, dynamic> body = {"note": note};

      await _apiManager.patchObject(url: url, body: body);
    } catch (e) {
      throw Exception('Error adding lead note: $e');
    }
  }

  Future<void> updateLeadStatus({
    required String leadId,
    required String status,
    required String subStage,
  }) async {
    try {
      final String url = "${APIConstants.crmLead}/$leadId/status";
      final Map<String, dynamic> body = {"status": status, "subStage": subStage};

      await _apiManager.patchObject(url: url, body: body);
    } catch (e) {
      throw Exception('Error updating lead status: $e');
    }
  }

  Future<void> assignLead({required String leadId, required String assignedUserId}) async {
    try {
      final String url = "${APIConstants.crmLead}/$leadId/assign";
      final Map<String, dynamic> body = {"assignedUserId": assignedUserId};

      await _apiManager.patchObject(url: url, body: body);
    } catch (e) {
      throw Exception('Error assigning lead: $e');
    }
  }

  Future<void> addLeadFollowUp({required String leadId, required String followUpDate}) async {
    try {
      final String url = "${APIConstants.crmLead}/$leadId/follow-up";
      final Map<String, dynamic> body = {"followUpDate": followUpDate};

      await _apiManager.patchObject(url: url, body: body);
    } catch (e) {
      throw Exception('Error adding lead follow-up: $e');
    }
  }

  Future<void> convertToRFQ({required String leadId}) async {
    try {
      final String url = "${APIConstants.crmLead}/$leadId/convert-to-rfq";
      final Map<String, dynamic> body = {}; // Empty body as trigger

      await _apiManager.patchObject(url: url, body: body);
    } catch (e) {
      throw Exception('Error converting lead to RFQ: $e');
    }
  }

  Future<void> logLeadCall({required String leadId}) async {
    try {
      final String url = "${APIConstants.crmLead}/$leadId/contact/call";
      final Map<String, dynamic> body = {};

      await _apiManager.postObject(url: url, body: body);
    } catch (e) {
      throw Exception('Error logging lead call: $e');
    }
  }

  Future<void> logLeadChat({required String leadId}) async {
    try {
      final String url = "${APIConstants.crmLead}/$leadId/contact/chat";
      final Map<String, dynamic> body = {};

      await _apiManager.postObject(url: url, body: body);
    } catch (e) {
      throw Exception('Error logging lead chat: $e');
    }
  }

  Future<void> logContactOutcome({
    required String leadId,
    required String outcome,
    required String notes,
  }) async {
    try {
      final String url = "${APIConstants.crmLead}/$leadId/contact/outcome";
      final Map<String, dynamic> body = {"outcome": outcome, "notes": notes};

      await _apiManager.postObject(url: url, body: body);
    } catch (e) {
      throw Exception('Error logging contact outcome: $e');
    }
  }

  Future<dynamic> getLeadMessages({required String leadId}) async {
    try {
      final String url = "${APIConstants.crmLead}/chat/$leadId/messages";
      final response = await _apiManager.get(url: url);
      return response;
    } catch (e) {
      throw Exception('Error fetching lead messages: $e');
    }
  }

  Future<void> sendLeadMessage({required String leadId, required String content}) async {
    try {
      final String url = "${APIConstants.crmLead}/chat/$leadId/messages";
      final Map<String, dynamic> body = {"content": content};

      await _apiManager.postObject(url: url, body: body);
    } catch (e) {
      throw Exception('Error sending lead message: $e');
    }
  }

  Future<void> qualifyLead({
    required String leadId,
    required String notes,
    required String budget,
    required String timeline,
  }) async {
    try {
      final String url = "${APIConstants.crmLead}/$leadId/qualify";
      final Map<String, dynamic> body = {"notes": notes, "budget": budget, "timeline": timeline};

      await _apiManager.patchObject(url: url, body: body);
    } catch (e) {
      throw Exception('Error qualifying lead: $e');
    }
  }

  Future<void> convertLead({required String leadId}) async {
    try {
      final String url = "${APIConstants.crmLead}/$leadId/convert";
      final Map<String, dynamic> body = {}; // Empty body as trigger

      await _apiManager.patchObject(url: url, body: body);
    } catch (e) {
      throw Exception('Error converting lead: $e');
    }
  }

  Future<void> rejectLead({required String leadId, required String reason}) async {
    try {
      final String url = "${APIConstants.crmLead}/$leadId/reject";
      final Map<String, dynamic> body = {"reason": reason};

      await _apiManager.patchObject(url: url, body: body);
    } catch (e) {
      throw Exception('Error rejecting lead: $e');
    }
  }

  Future<dynamic> getLeadsSummary() async {
    try {
      const String url = "${APIConstants.crmLead}/summary";
      final response = await _apiManager.get(url: url);
      return response;
    } catch (e) {
      throw Exception('Error fetching leads summary: $e');
    }
  }
}
