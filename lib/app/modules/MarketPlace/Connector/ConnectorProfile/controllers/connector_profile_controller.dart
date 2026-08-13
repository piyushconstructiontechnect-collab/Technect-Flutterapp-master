import "dart:developer";

import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/Authentication/login/models/UserModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ConnectorProfile/models/PocModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ConnectorProfile/models/persona_profile_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ConnectorProfile/services/AddKycService.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/controller/home_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/switchAccount/switch_account_controller.dart';

class ConnectorProfileController extends GetxController {
  final selectedTabIndex = 0.obs;
  final isLoading = false.obs;
  final isPocLoading = false.obs;
  final isSwitch = false.obs;
  Rxn<PocModel> profileDatas = Rxn<PocModel>();

  Rxn<PersonaResponse> personaData = Rxn<PersonaResponse>();

  /// ✅ Robust POC details getter that checks both dedicated fetch and global state
  PocDetails? get pocDetails {
    // 1. Try from dedicated profileDatas fetch
    final fromDatas = profileDatas.value?.connector?.pocDetails;
    if (fromDatas != null && fromDatas.pocName != null) return fromDatas;

    // 2. Fallback: Try from global connectorProfile (reactive from CommonController)
    final fromGlobal = connectorProfile?.pocDetails;
    if (fromGlobal != null) {
      if (fromGlobal is Map<String, dynamic>) {
        return PocDetails.fromJson(fromGlobal);
      } else if (fromGlobal is Map) {
        return PocDetails.fromJson(Map<String, dynamic>.from(fromGlobal));
      }
    }

    return null;
  }

  HomeController get homeController => Get.find<HomeController>();

  dynamic get profileData {
    final common = Get.find<CommonController>();
    return myPref.role.val == "connector" ? common.profileDataM.value : common.profileData.value;
  }

  dynamic get connectorProfile {
    final data = profileData;
    if (myPref.role.val == "connector") {
      return data.connectorProfile;
    } else {
      return data.data?.connectorProfile;
    }
  }

  UserModel? get userData {
    final data = profileData;
    if (myPref.role.val == "connector") {
      return null;
    } else {
      return data.data?.user as UserModel?;
    }
  }

  int get profileCompletionPercentage {
    final cp = connectorProfile;
    if (cp == null) return 0;
    try {
      return (cp.profileCompletionPercentage as num?)?.toInt() ?? 0;
    } catch (_) {
      return 0;
    }
  }

  final aadhaarController = TextEditingController();
  RxBool isVerified = false.obs;

  Future<void> proceedKyc() async {
    isLoading.value = true;
    try {
      final response = await AddKycService().connectorAddKYC(
        aadhaar: aadhaarController.text.trim(),
      );
      if (response.success) {
        myPref.role.val = "connector";
        Get.find<SwitchAccountController>().updateRole(role: "connector");
        Get.offAllNamed(Routes.MAIN);
      } else {
        SnackBars.errorSnackBar(content: response.message);
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: "Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pointOfContact() async {
    isPocLoading.value = true;

    try {
      PersonaResponse? data;

      // ======================
      // ✅ CACHE CHECK
      // ======================
      final cachedProfile = myPref.getPersonaData();

      if (cachedProfile != null) {
        log("📦 Loaded from cache");

        final safe = safeMap(cachedProfile);

        if (safe != null) {
          try {
            data = PersonaResponse.fromJson(safe);
          } catch (e) {
            log("❌ Cache parse failed: $e");
            myPref.clearPersonaData();
          }
        } else {
          log("❌ Cache corrupted, clearing...");
          myPref.clearPersonaData();
        }
      }

      // ======================
      // 🌐 API CALL IF CACHE EMPTY
      // ======================
      if (data == null) {
        log("🌐 Calling API getProfileId");

        final apiData = await AddKycService().getProfileId();

        myPref.setPersonaData(apiData.toJson());
        data = apiData;

        log("💾 Saved to cache");
      }

      // ======================
      // ✅ SAFE ASSIGNMENT
      // ======================
      personaData.value = data;

      final personas = data.profiles ?? [];

      final profile = personas.where((e) => e.profileType == "connector").toList();

      if (profile.isEmpty || profile.first.profileId == null || profile.first.profileId!.isEmpty) {
        SnackBars.errorSnackBar(content: "Profile ID not found");
        return;
      }

      final profileId = profile.first.profileId!;

      myPref.setProfileId(profileId);

      final response = await AddKycService().getPointOfContact(profileId);

      if (response.success == true) {
        profileDatas.value = response;
      }
    } catch (e) {
      log("❌ POC Error: $e");
      SnackBars.errorSnackBar(content: "Error: $e");
    } finally {
      isPocLoading.value = false;
    }
  }

  Map<String, dynamic>? safeMap(dynamic data) {
    if (data == null) return null;

    if (data is Map<String, dynamic>) return data;

    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }

    return null;
  }

  @override
  void onInit() {
    super.onInit();
    if (myPref.getToken().isNotEmpty) {
      if (myPref.role.val == "connector") {
        pointOfContact();
      }
    }
    if (Get.arguments != null) {
      isSwitch.value = true;
    }
    Get.lazyPut(() => HomeController());
  }
}
