import "dart:developer";

import 'package:construction_technect/app/core/services/app_service.dart';
import 'package:construction_technect/app/core/utils/app_validate.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/SignUpService/sign_up_service.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/model/gst_details_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ConnectorProfile/models/persona_profile_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ConnectorProfile/services/AddKycService.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/controller/connector_home_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ProjectDetails/controllers/edit_product_controller.dart';

class SwitchAccountController extends GetxController {
  final AppHiveService _appHiveService = Get.find<AppHiveService>();
  final ConnectorHomeController controller = Get.put(ConnectorHomeController());
  final CommonController commonController = Get.find<CommonController>();

  RxString currentRole = ''.obs;

  RxBool hasPartnerAccount = false.obs;
  RxBool hasConnectorAccount = false.obs;
  RxBool isPartnerProfileComplete = false.obs;
  RxString partnerStatus = "".obs;
  RxList<Profile> personaProfiles = <Profile>[].obs;

  // GST Verification States
  final gstController = TextEditingController();
  RxBool isVerified = false.obs; // GST Availability
  RxBool isGSTValid = false.obs; // GST Verification Success
  Rx<DetailsGST> detailsGST = DetailsGST().obs;
  final MainSignUpService _signUpService = Get.put(MainSignUpService());

  /// 📥 Fetches persona profiles and their statuses (draft/completed)
  Future<void> fetchPersonaProfiles() async {
    try {
      final res = await AddKycService().getProfileId();
      if (res.success == true && res.profiles != null) {
        personaProfiles.assignAll(res.profiles!);
        final merchant = res.profiles!.firstWhere(
          (e) => (e.profileType ?? "").toLowerCase() == "merchant",
          orElse: () => Profile(),
        );
        partnerStatus.value = merchant.profileStatus ?? "";
        isPartnerProfileComplete.value =
            (merchant.profileStatus ?? "").toLowerCase() == "completed";
      }
    } catch (e) {
      log("❌ Fetch Persona Error: $e");
    }
  }

  Future<void> switchAccount(BuildContext context) async {
    if (commonController.isGuestMode.value) {
      if (currentRole.value == 'partner') {
        currentRole.value = 'connector';
        myPref.setRole("connector");
        myPref.role.val = currentRole.value;
        Get.back();
        Get.offAllNamed(Routes.CONNECTOR_MARKET_PLACE);
      } else {
        currentRole.value = 'partner';
        myPref.setRole("partner");
        myPref.role.val = currentRole.value;
        Get.back();
        Get.offAllNamed(Routes.MAIN);
      }
      return;
    }

    await fetchPersonaProfiles();
    final List<Profile> profiles = personaProfiles;

    if (currentRole.value == 'partner') {
      // 🔹 Merchant to Connector Switch
      final connectorProfile = profiles.firstWhere(
        (e) => (e.profileType ?? "").toLowerCase() == "connector",
        orElse: () => Profile(),
      );

      if (connectorProfile.profileId != null) {
        final success = await switchProfile(
          connectorProfile.profileId!,
          connectorProfile.profileType ?? "",
        );
        if (!success) {
          Get.back();
          return;
        }
        currentRole.value = 'connector';
        myPref.setRole("connector");
        myPref.role.val = currentRole.value;
        await commonController.refreshProfile();
        await controller.getConnectorModuleData();
        await EditProductController().fetchProjects();
        Get.back();
        Get.offAllNamed(Routes.MAIN);
      } else {
        SnackBars.errorSnackBar(content: "Connector account not found.");
      }
    } else {
      // 🔹 Connector to Merchant Switch
      final merchantProfile = profiles.firstWhere(
        (e) => (e.profileType ?? "").toLowerCase() == "merchant",
        orElse: () => Profile(),
      );

      if (merchantProfile.profileId != null) {
        final String status = (merchantProfile.profileStatus ?? "").toLowerCase();

        if (status == "draft") {
          SnackBars.infoSnackBar(content: "Your merchant account is pending approval.");
          return;
        }

        final success = await switchProfile(
          merchantProfile.profileId!,
          merchantProfile.profileType ?? "",
        );
        if (!success) {
          Get.back();
          return;
        }

        currentRole.value = 'partner';
        myPref.setRole("partner");
        myPref.role.val = currentRole.value;
        await commonController.refreshProfile();
        await controller.getConnectorModuleData();

        Get.back();
        Get.offAllNamed(Routes.MAIN);
      } else {
        SnackBars.errorSnackBar(content: "Merchant account not found.");
      }
    }
  }

  /// 🔓 Opens a clean, modern GST verification dialog to complete Merchant activation
  void showGstVerificationDialog(String? profileId, BuildContext context) {
    gstController.clear();
    isVerified.value = false;
    isGSTValid.value = false;
    final RxBool isGSTLoading = false.obs;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("GST Verification", style: MyTexts.bold20.copyWith(color: MyColors.gray2E)),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, color: Colors.grey),
                  ),
                ],
              ),
              const Gap(12),
              Text(
                "Please enter your 15-digit GSTIN to activate your Merchant account and start selling.",
                style: MyTexts.medium14.copyWith(color: Colors.grey),
              ),
              const Gap(24),
              CommonTextField(
                headerText: "GST Number",
                hintText: "e.g. 27AAAAA0000A1Z5",
                controller: gstController,
                inputFormatters: [LengthLimitingTextInputFormatter(15), UpperCaseTextFormatter()],
                onChange: (val) {
                  if ((val ?? "").length == 15) {
                    validateGSTAvailability();
                  }
                },
              ),
              const Gap(8),
              Obx(
                () => isVerified.value
                    ? Text(
                        "✅ This GST is available",
                        style: MyTexts.medium12.copyWith(color: Colors.green),
                      )
                    : const SizedBox.shrink(),
              ),
              const Gap(24),
              Obx(
                () => RoundedButton(
                  isLoading: isGSTLoading.value,
                  buttonName: "Verify & Switch",
                  onTap: () async {
                    final gst = gstController.text.trim();
                    if (gst.length < 15) {
                      SnackBars.errorSnackBar(content: "Please enter a valid 15-digit GST number");
                      return;
                    }

                    isGSTLoading.value = true;
                    try {
                      // Check availability first
                      await validateGSTAvailability();
                      if (!isVerified.value) {
                        SnackBars.errorSnackBar(
                          content: "This GST is already registered or invalid.",
                        );
                        isGSTLoading.value = false;
                        return;
                      }

                      // Check if GST is already verified locally or has been submitted to avoid redundant calls
                      if (myPref.getGst().isEmpty || !myPref.getKYC()) {
                        await verifyGSTDetails();
                      } else {
                        isGSTValid.value = true;
                      }

                      if (isGSTValid.value) {
                        // After GST is verified, store it and check status to switch or show popup
                        myPref.setKYC(true);
                        myPref.setIsGstKycCompleted(true);
                        await checkMerchantStatusAndSwitch(context);
                      } else {
                        SnackBars.errorSnackBar(
                          content: "GST verification failed. Please check the number.",
                        );
                      }
                    } catch (e) {
                      SnackBars.errorSnackBar(content: "Error: $e");
                    } finally {
                      isGSTLoading.value = false;
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 🚀 Checks merchant approval status and performs switch OR shows auto-closing popup
  Future<void> checkMerchantStatusAndSwitch(BuildContext context) async {
    try {
      await fetchPersonaProfiles();

      final merchant = personaProfiles.firstWhere(
        (e) => (e.profileType ?? "").toLowerCase() == "merchant",
        orElse: () => Profile(),
      );

      final String status = (merchant.profileStatus ?? "").toLowerCase();
      final String? targetId = merchant.profileId;

      if (targetId == null || targetId.isEmpty) {
        // If no merchant profile at all, we stay on verification or handle accordingly
        return;
      }

      if (status == "completed") {
        // ✅ APPROVED: Direct Switch
        final switchResult = await switchProfileDetailed(targetId, "merchant");

        if (switchResult.success) {
          currentRole.value = 'partner';
          myPref.setRole("partner");
          myPref.role.val = currentRole.value;
          await commonController.refreshProfile();
          SnackBars.successSnackBar(content: "Switched to Merchant account successfully.");
          if (Navigator.canPop(context)) Navigator.pop(context); // Close dialog if open
          Get.offAllNamed(Routes.MAIN);
        } else if (switchResult.message.toLowerCase().contains("completed")) {
          // Switch failed due to incomplete details (business name etc)
          if (Navigator.canPop(context)) Navigator.pop(context);
          Get.toNamed(Routes.PROFILE, arguments: {"isSwitch": true});
          SnackBars.infoSnackBar(
            content: "Direct switch failed. Please complete remaining profile details.",
          );
        } else {
          SnackBars.errorSnackBar(content: switchResult.message);
        }
      } else {
        // ⏳ PENDING: Show 3-second auto-closing popup
        if (Navigator.canPop(context)) Navigator.pop(context); // Close input dialog

        Get.dialog(
          Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.access_time_filled_rounded, size: 60, color: Colors.orange),
                  const Gap(20),
                  Text("Approval Pending", style: MyTexts.bold18.copyWith(color: MyColors.gray2E)),
                  const Gap(12),
                  Text(
                    "Your Merchant account is not approved. When it's approved, you can switch.",
                    textAlign: TextAlign.center,
                    style: MyTexts.medium14.copyWith(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        );

        // Auto-close after 3 seconds
        Future.delayed(const Duration(seconds: 3), () {
          if (Get.isDialogOpen ?? false) {
            Get.back();
          }
        });
      }
    } catch (e) {
      log("❌ checkMerchantStatusAndSwitch Error: $e");
    }
  }

  Future<void> verifyGSTDetails() async {
    try {
      final response = await _signUpService.verifyGST(gstNumber: gstController.text.trim());
      if (response.success == true) {
        isGSTValid.value = true;
        myPref.setKYC(true);
        detailsGST.value = response;
        myPref.setGst(gstController.text.trim());
      } else {
        isGSTValid.value = false;
        SnackBars.errorSnackBar(content: response.message ?? 'GST verification failed');
      }
    } catch (e) {
      isGSTValid.value = false;
      log("Error verifyGSTDetails: $e");
    }
  }

  Future<void> validateGSTAvailability() async {
    try {
      final value = gstController.text.trim();
      if (value.isEmpty) return;
      isVerified.value = await Validate.validateGSTAvailability(value);
    } catch (e) {
      log("Error validateGSTAvailability: $e");
      isVerified.value = false;
    }
  }

  final ApiManager apiManager = ApiManager();

  Future<bool> switchProfile(String profileId, String profileType) async {
    final res = await switchProfileDetailed(profileId, profileType);
    if (!res.success) {
      SnackBars.errorSnackBar(content: res.message);
    }
    return res.success;
  }

  Future<SwitchResult> switchProfileDetailed(String profileId, String profileType) async {
    try {
      final body = {"profileId": profileId, "profileType": profileType};
      log("📡 Switching role profileId: $profileId, profileType: $profileType");

      final switchResponse = await apiManager.postObject(
        url: APIConstants.switchAccount,
        body: body,
      );
      final String? token = switchResponse["token"];

      if (token != null && token.isNotEmpty) {
        await _appHiveService.setToken(token);
        myPref.setToken(token);
        myPref.setProfileId(profileId); // ✅ Save active profileId
        Get.printInfo(info: "✅ New token and profileId stored successfully");
        return SwitchResult(success: true, message: "Success");
      }
      return SwitchResult(success: false, message: "Failed to switch account.");
    } catch (e) {
      Get.printInfo(info: "❌ Switch Profile Error: $e");
      final String errorMessage = e
          .toString()
          .replaceAll("Exception: ", "")
          .replaceAll("Error During Communication: ", "");
      return SwitchResult(success: false, message: errorMessage);
    }
  }

  Future<void> addConnectorAccount(BuildContext context) async {
    if (commonController.checkGuestAndRedirect(context)) return;
    if (myPref.role.val == "partner") {
      final success = await becomeConnector();
      if (!success) {
        Get.back();
        return;
      }
      currentRole.value = 'connector';
      myPref.setRole("connector");
      myPref.role.val = currentRole.value;
      await commonController.refreshProfile();
      await controller.getConnectorModuleData();
      await EditProductController().fetchProjects();
      Get.back();
      Get.offAllNamed(Routes.MAIN);
    } else {
      Get.back();
      Get.toNamed(Routes.CONNECTOR_PROFILE, arguments: {"isSwitch": true});
    }
  }

  Future<bool> becomeConnector() async {
    try {
      final becomeConnectorResponse = await apiManager.postObject(
        url: "/v1/api/auth/profiles/merchant/become-connector",
        body: {},
      );
      final String? token = becomeConnectorResponse["token"];

      if (token != null && token.isNotEmpty) {
        await _appHiveService.setToken(token);
        myPref.setToken(token);
        Get.printInfo(info: "✅ New token stored successfully");
        return true;
      }
      return false;
    } catch (e) {
      Get.printInfo(info: "❌ becomeConnector Error: $e");
      SnackBars.errorSnackBar(content: "Failed to create connector profile.");
      return false;
    }
  }

  Future<void> updateRole({required String role}) async {
    try {
      final Map<String, dynamic> fields = {'marketplace_role': role};
      final _ = await apiManager.putMultipart(
        url: APIConstants.updateProfile,
        fields: fields,
      );
    } catch (e, st) {
      SnackBars.errorSnackBar(content: "Update failed: $e $st");
    }
  }

  @override
  void onInit() {
    super.onInit();
    final CommonController commonController = Get.find<CommonController>();
    Future.microtask(() async {
      if (myPref.getToken().isNotEmpty && !commonController.isGuestMode.value) {
        if (myPref.role.val == "connector") {
          await commonController.fetchProfileDataM();
        } else {
          await commonController.fetchProfileData();
        }
        await fetchPersonaProfiles();
      }
      currentRole.value = myPref.role.val;
    });
  }
}

class SwitchResult {
  final bool success;
  final String message;
  SwitchResult({required this.success, required this.message});
}
