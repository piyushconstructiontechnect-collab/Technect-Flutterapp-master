import 'dart:developer';

import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TeamAndRole/AddTeam/service/add_team_service.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TeamAndRole/RoleManagement/models/GetAllRoleModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TeamAndRole/RoleManagement/models/GetTeamListModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TeamAndRole/RoleManagement/models/TeamStatsModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TeamAndRole/RoleManagement/services/GetAllRoleService.dart';

class RoleManagementController extends GetxController {
  final RxList<GetAllRole> roles = <GetAllRole>[].obs;
  Rx<TeamStatistics> teamStatistics = TeamStatistics().obs;

  RxBool showRoles = true.obs;

  final Rx<TeamStatsModel?> teamStats = Rx<TeamStatsModel?>(null);
  AddTeamService addTeamService = AddTeamService();
  final isLoading = false.obs;
  final isLoadingTeam = false.obs;
  final isLoadingTeamStats = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      showRoles.value = Get.arguments["isRole"] ?? true;
    }
    loadRoles();
  }

  @override
  void onReady() {
    super.onReady();
    // screen visible hone par fetch karo
    fetchRoles();
  }

  Future<void> loadRoles() async {
    await _loadRolesFromStorage();
  }

  Future<void> _loadRolesFromStorage() async {
    final cachedRoleModel = myPref.getRoleModelData();
    if (cachedRoleModel != null && cachedRoleModel.customRoles!.isNotEmpty) {
      roles.assignAll(cachedRoleModel.customRoles ?? []);
      // if (cachedRoleModel.statistics != null) {
      //   teamStatistics.value = cachedRoleModel.statistics!;
      // }
      fetchRoles();
    } else {
      await fetchRoles();
    }
  }

  Future<void> _saveRolesToStorage() async {
    await myPref.saveRoles(roles.toList());
  }

  Future<void> fetchRoles() async {
    try {
      isLoading.value = true;
      final result = await GetAllRoleService().fetchAllRoles();
      roles.assignAll(result.customRoles ?? []);
      // teamStatistics.value = result.statistics!;
      myPref.setRoleModelData(result);
    } catch (e) {
      // ignore: avoid_print
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteTeamMember(String teamMemberId) async {
    try {
      isLoadingTeam.value = true;
      await addTeamService.deleteTeamMember(teamMemberId);
      await Get.find<CommonController>().refreshTeamList();
      await Get.find<CommonController>().fetchTeamList();
      SnackBars.successSnackBar(content: "Member deleted successfully");
    } catch (e) {
      log('deleteTeamMember error: $e');
      String msg = e.toString();
      if (msg.contains(
        "Exception: Error deleting team member: Error During Communication: Invalid Request: ",
      )) {
        msg = msg
            .split(
              "Exception: Error deleting team member: Error During Communication: Invalid Request: ",
            )
            .last;
      }
      if (msg.contains(",")) {
        msg = msg.split(",").first;
      }

      Get.defaultDialog(
        title: "Action Failed",
        middleText: msg.trim(),
        // textConfirm: "OK",
        // confirmTextColor: Colors.white,
        // buttonColor: MyColors.primary,
        // onConfirm: () => Navigator.pop(context),
      );
    } finally {
      isLoadingTeam.value = false;
    }
  }

  Future<void> refreshRoles() async {
    await fetchRoles();
  }

  Future<void> deleteRole(String roleId) async {
    try {
      isLoading.value = true;
      await GetAllRoleService().deleteRole(roleId);
      await fetchRoles();
      SnackBars.successSnackBar(content: "Role deleted successfully");
    } catch (e) {
      log('deleteRole error: $e');
      String msg = e.toString();
      if (msg.contains(
        "Exception: Error deleting role: Error During Communication: Invalid Request: ",
      )) {
        msg = msg
            .split("Exception: Error deleting role: Error During Communication: Invalid Request: ")
            .last;
      }
      if (msg.contains(",")) {
        msg = msg.split(",").first;
      }

      Get.defaultDialog(
        title: "Action Failed",
        middleText: msg.trim(),
        // textConfirm: "",
        // confirmTextColor: Colors.white,
        // buttonColor: MyColors.primary,
        // onConfirm: () => Navigator.pop(context),
      );
    } finally {
      isLoading.value = false;
    }
  }
}
