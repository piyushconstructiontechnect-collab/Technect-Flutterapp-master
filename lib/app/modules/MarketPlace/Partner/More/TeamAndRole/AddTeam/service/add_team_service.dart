import 'package:construction_technect/app/core/utils/imports.dart';

class AddTeamService {
  ApiManager apiManager = ApiManager();

  Future<dynamic> addTeam({
    required Map<String, dynamic> fields,
  }) async {
    try {
      final response = await apiManager.postObject(
        url: APIConstants.teamMember,
        body: fields,
      );
      return response;
    } catch (e, st) {
      throw Exception('Error adding team: $e , $st');
    }
  }

  Future<dynamic> updateTeam({
    required Map<String, dynamic> fields,
    required String id,
  }) async {
    try {
      final response = await apiManager.patchObject(
        url: '${APIConstants.teamMember}/$id',
        body: fields,
      );
      return response;
    } catch (e, st) {
      throw Exception('Error updating team: $e , $st');
    }
  }

  Future<void> deleteTeamMember(String teamMemberId) async {
    try {
      await apiManager.postObject(
        url: "${APIConstants.deleteTeamMember}$teamMemberId",
        body: {},
      );
    } catch (e, st) {
      throw Exception('Error deleting team member: $e , $st');
    }
  }
}
