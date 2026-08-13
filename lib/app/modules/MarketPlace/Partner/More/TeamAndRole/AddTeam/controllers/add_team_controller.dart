import 'dart:developer';
import 'dart:io';

import 'package:construction_technect/app/core/utils/CommonConstant.dart';
import 'package:construction_technect/app/core/utils/app_validate.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TeamAndRole/AddTeam/service/add_team_service.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TeamAndRole/RoleManagement/models/GetAllRoleModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TeamAndRole/RoleManagement/models/GetTeamListModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TeamAndRole/RoleManagement/services/GetAllRoleService.dart';
import 'package:image_picker/image_picker.dart';

class AddTeamController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final fNameController = TextEditingController();
  final lNameController = TextEditingController();
  final emialIdController = TextEditingController();
  final phoneNumberController = TextEditingController();
  final passwordController = TextEditingController();
  AddTeamService addTeamService = AddTeamService();
  GetAllRoleService getAllRoleService = GetAllRoleService();
  RxBool isLoading = false.obs;
  final Rx<TeamListData> teamDetailsModel = TeamListData().obs;
  RxBool isEdit = false.obs;
  RxList<GetAllRole> roles = <GetAllRole>[].obs;
  Rx<GetAllRole>? selectedRole = GetAllRole().obs;
  RxString emailError = "".obs;
  RxBool isEmailValidating = false.obs;
  RxBool isActive = true.obs;

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile == null) return;
    final compressedFile = await CommonConstant().compressImage(
      File(pickedFile.path),
    );
    selectedImage.value = File(compressedFile.path);
  }

  Rx<File?> selectedImage = Rx<File?>(null);
  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    // Load roles from cache immediately to prevent "No element" error
    final cachedRoles = myPref.getRoles();
    if (cachedRoles != null && cachedRoles.isNotEmpty) {
      roles.assignAll(cachedRoles);
    }
    
    fetchRoles();
    final arg = Get.arguments;
    if (arg != null) {
      teamDetailsModel.value = arg['data'];
      loadTeamData();
    }
    super.onInit();
  }

  Future<void> pickImageBottomSheet(BuildContext context) {
    return Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: MyColors.gray2E),
              title: Text(
                "Camera",
                style: MyTexts.medium15.copyWith(color: MyColors.gray2E),
              ),
              onTap: () {
                Get.back();
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo, color: MyColors.gray2E),
              title: Text(
                "Gallery",
                style: MyTexts.medium15.copyWith(color: MyColors.gray2E),
              ),
              onTap: () {
                Get.back();
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> fetchRoles() async {
    try {
      final res = await getAllRoleService.fetchAllRoles();
      if (res.success == true && res.customRoles != null) {
        roles.assignAll(res.customRoles!);
        myPref.saveRoles(res.customRoles!); // Optional: update cache
      }
    } catch (e) {
      debugPrint("Error fetching roles: $e");
      // Fallback to cache if API fails
      final cachedRoles = myPref.getRoles();
      if (cachedRoles != null && cachedRoles.isNotEmpty) {
        roles.assignAll(cachedRoles);
      }
    }
  }

  void loadTeamData() {
    isEdit.value = true;
    fNameController.text = teamDetailsModel.value.firstName ?? '';
    lNameController.text = teamDetailsModel.value.lastName ?? '';
    emialIdController.text = teamDetailsModel.value.emailId ?? '';
    phoneNumberController.text = teamDetailsModel.value.mobileNumber ?? '';
    isActive.value = teamDetailsModel.value.isActive ?? true;
    if (roles.isNotEmpty) {
      selectedRole!.value = roles.firstWhere(
        (element) => element.id == teamDetailsModel.value.teamRoleId.toString(),
        orElse: () {
          return roles.first;
        },
      );
    }
  }

  Future<void> addTeam() async {
    isLoading.value = true;

    Map<String, dynamic> fields;

    if (isEdit.value) {
      fields = {
        "role": selectedRole?.value.roleName ?? '',
        "active": isActive.value,
        "customRoleId": selectedRole?.value.id ?? '',
      };
    } else {
      fields = {
        "firstName": fNameController.text.trim(),
        "lastName": lNameController.text.trim(),
        "email": emialIdController.text.trim(),
        "phone": phoneNumberController.text.trim(),
        "customRoleId": selectedRole?.value.id ?? '',
        "role": selectedRole?.value.roleName ?? '',
      };
      fields["password"] = passwordController.text.trim();
    }
    try {
      dynamic response;
      if (isEdit.value) {
        response = await addTeamService.updateTeam(
          fields: fields,
          id: teamDetailsModel.value.id ?? '',
        );
      } else {
        response = await addTeamService.addTeam(fields: fields);
      }

      if (response != null && response['success'] == true) {
        SnackBars.successSnackBar(
          content: isEdit.value
              ? "Team member updated successfully"
              : "Team member added successfully",
        );
        await Get.find<CommonController>().refreshTeamList();
        isLoading.value = false;
        Navigator.pop(Get.context!, true);
      } else {
        isLoading.value = false;
        SnackBars.errorSnackBar(
          content: response != null ? response['message'] ?? "Action failed" : "Action failed",
        );
      }
    } catch (e) {
      isLoading.value = false;
      log("Error in addTeam: $e");
    }
  }

  Future<void> deleteTeamMember(String teamMemberId) async {
    try {
      isLoading.value = true;
      await addTeamService.deleteTeamMember(teamMemberId);
      await Get.find<CommonController>().refreshTeamList();
      await Get.find<CommonController>().fetchTeamList();
    } catch (e) {
      // ignore: avoid_print
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> filedValidation() async {
    if (!isEdit.value) {
      await addTeam();
    } else {
      await addTeam();
    }
  }

  Future<void> validateEmailAvailability(String email) async {
    isEmailValidating.value = true;
    emailError.value = await Validate.validateEmailAsync(email) ?? "";
    isEmailValidating.value = false;
  }
}
