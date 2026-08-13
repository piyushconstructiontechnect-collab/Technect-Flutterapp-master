import 'dart:developer';

import 'package:construction_technect/app/core/utils/app_validate.dart';
import 'package:construction_technect/app/core/utils/common_appbar.dart';
import 'package:construction_technect/app/core/utils/globals.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/widgets/common_dropdown.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ConnectorProfile/controllers/connector_profile_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ConnectorProfile/models/PocModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ConnectorProfile/services/AddKycService.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/profile_model.dart'
    as connector;
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/ProfileModel.dart' as partner;
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/services/HomeService.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/Profile/controllers/poc_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/Profile/controllers/profile_controller.dart'
    as merchant;

class EditPocProfile extends StatelessWidget {
  final bool isNew;
  final String? role; // 'connector' or 'partner'
  final dynamic poc; // Optional pre-filled data object
  EditPocProfile({super.key, this.isNew = false, this.role, this.poc});

  final EditPocProfileController controller = Get.put(EditPocProfileController());

  @override
  Widget build(BuildContext context) {
    controller.isNew.value = isNew;

    // Use the passed POC data if available, ensuring it's used immediately
    if (poc != null) {
      if (!identical(controller.initialPoc, poc)) {
        controller.initialPoc = poc;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) {
            controller.prefillData(force: true);
          }
        });
      }
    }

    if (role != null) {
      final normalizedRole = role!.toLowerCase();
      if (controller.currentRole.value != normalizedRole) {
        controller.currentRole.value = normalizedRole;
        controller.prefillData(force: true);
      }
    } else if (controller.currentRole.value.isEmpty) {
      controller.currentRole.value = myPref.role.val.toLowerCase();
      controller.prefillData(force: true);
    }

    return LoaderWrapper(
      isLoading: controller.isLoading,
      child: GestureDetector(
        onTap: hideKeyboard,
        child: Scaffold(
          backgroundColor: Colors.white,

          appBar: CommonAppBar(
            title: Text(isNew ? 'Add POC Details' : 'Edit POC Details'),
            isCenter: true,
          ),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: const ButtonStyle(
                      backgroundColor: MaterialStatePropertyAll(Colors.white),
                      side: MaterialStatePropertyAll(BorderSide(color: MyColors.primary)),
                    ),
                    onPressed: () {
                      Get.back(closeOverlays: true);
                    },
                    child: const Text("Discard", style: TextStyle(color: MyColors.primary)),
                  ),
                ),
                const Gap(16),
                Expanded(
                  child: OutlinedButton(
                    style: const ButtonStyle(
                      backgroundColor: MaterialStatePropertyAll(MyColors.primary),
                    ),
                    onPressed: () {
                      if (controller.formKey.currentState!.validate()) {
                        controller.updatePOCDetails();
                      }
                    },
                    child: Text("Save", style: TextStyle(color: MyColors.white)),
                  ),
                ),
                // Expanded(
                //   child: RoundedButton(
                //     buttonName: isNew ? "Save" : "Save",
                //     onTap: () {
                //       if (controller.formKey.currentState!.validate()) {
                //         controller.updatePOCDetails();
                //       }
                //     },
                //   ),
                // ),
              ],
            ),
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: controller.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CommonTextField(
                      hintText: "Enter POC Name",
                      headerText: "POC Name",
                      isRed: true,
                      controller: controller.nameController,
                      validator: (value) => Validate.validateName(value, fieldName: "POC Name"),
                    ),
                    const Gap(16),
                    CommonDropdown<String>(
                      hintText: "Select Designation",
                      headerText: "Designation",
                      items: controller.designationOptions,
                      selectedValue: controller.selectedDesignation,
                      itemLabel: (item) => item,
                      onChanged: (value) {
                        controller.showOtherDesignation.value = (value == 'Others');
                        if (value != 'Others') {
                          controller.otherDesignationController.clear();
                        }
                      },
                      validator: (value) => value == null ? "Please select designation" : null,
                    ),
                    Obx(
                      () => controller.showOtherDesignation.value
                          ? Column(
                              children: [
                                const Gap(16),
                                CommonTextField(
                                  hintText: "Enter Other Designation",
                                  headerText: "Other Designation",
                                  isRed: true,
                                  controller: controller.otherDesignationController,
                                  validator: (value) => controller.showOtherDesignation.value
                                      ? Validate.validateNull(value, "Other Designation")
                                      : null,
                                ),
                              ],
                            )
                          : const SizedBox.shrink(),
                    ),
                    const Gap(16),
                    CommonTextField(
                      hintText: "Enter Phone Number",
                      headerText: "Phone Number",
                      isRed: true,
                      controller: controller.phoneController,
                      keyboardType: TextInputType.phone,
                      validator: (value) => Validate.validateMobileNumber(value),
                    ),
                    const Gap(16),
                    CommonTextField(
                      hintText: "Enter Alternate Phone Number",
                      headerText: "Alternate Phone Number",
                      isRed: true,
                      controller: controller.altPhoneController,
                      keyboardType: TextInputType.phone,
                      validator: (value) => Validate.validateMobileNumber(value),
                    ),
                    const Gap(16),
                    CommonTextField(
                      hintText: "Enter Email Address",
                      headerText: "Email Address",
                      isRed: true,
                      controller: controller.emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) => Validate.validateEmail(value),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class EditPocProfileController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final otherDesignationController = TextEditingController();
  final phoneController = TextEditingController();
  final altPhoneController = TextEditingController();
  final emailController = TextEditingController();

  final RxString currentRole = "".obs;
  final RxBool isNew = false.obs;
  dynamic initialPoc;

  final List<String> designationOptions = [
    'manufacturer',
    'Architect',
    'designer',
    'Company',
    'Contractors',
    'Civil engineer',
    'House owner',
    'Others',
  ];

  final RxnString selectedDesignation = RxnString();
  final RxBool showOtherDesignation = false.obs;

  final RxBool isLoading = false.obs;
  final AddKycService _kycService = AddKycService();
  final HomeService _homeService = Get.find<HomeService>();

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      initialPoc = Get.arguments;
      _populateFieldsFromObject(initialPoc);
    } else {
      if (currentRole.value.isEmpty) {
        currentRole.value = myPref.role.val.toLowerCase();
      }
      prefillData();
    }
  }

  void prefillData({bool force = false}) {
    _prefillData();
  }

  void _prefillData() {
    if (isNew.value) {
      log("EditPocProfileController: isNew is true, skip prefill");
      _populateFields(null, null, null, null, null);
      return;
    }

    // 1. PRIMARY SOURCE: Use 'poc' passed via constructor (initialPoc)
    if (initialPoc != null) {
      log("EditPocProfileController: Using passed poc object");
      _populateFieldsFromObject(initialPoc);
      
      // If we have successfully populated the name and phone, we consider the pre-fill complete.
      if (nameController.text.isNotEmpty && phoneController.text.isNotEmpty) {
        log("EditPocProfileController: Data successfully populated from initialPoc.");
        return;
      }
    }

    log("EditPocProfileController: Property fields missing after initialPoc check. Trying fallbacks...");

    String? name;
    String? designation;
    String? phone;
    String? altPhone;
    String? email;
    final String role = currentRole.value.toLowerCase();

    // 2. FALLBACK SOURCES
    if (role == 'connector') {
      try {
        final cpController = Get.find<ConnectorProfileController>();
        final poc = cpController.profileDatas.value?.connector?.pocDetails;
        name = poc?.pocName;
        designation = poc?.pocDesignation;
        phone = poc?.pocPhone;
        altPhone = poc?.pocAlternatePhone;
        email = poc?.pocEmail;
      } catch (_) {}
    } else {
      // Role is 'partner'
      try {
        if (Get.isRegistered<PointOfContactController>()) {
          final pocController = Get.find<PointOfContactController>();
          final poc = pocController.pointOfContact?.value;
          name = _getNonNull(name, poc?.pocName);
          designation = _getNonNull(designation, poc?.pocDesignation);
          phone = _getNonNull(phone, poc?.pocPhone);
          altPhone = _getNonNull(altPhone, poc?.pocAlternatePhone);
          email = _getNonNull(email, poc?.pocEmail);
        }
      } catch (_) {}

      try {
        final common = Get.find<CommonController>();
        final poc = common.profileData.value.data?.merchantProfile?.pointOfContact;
        name = _getNonNull(name, poc?.name);
        designation = _getNonNull(designation, poc?.relation);
        phone = _getNonNull(phone, poc?.phoneNumber);
        altPhone = _getNonNull(altPhone, poc?.alternativePhoneNumber);
        email = _getNonNull(email, poc?.email);
      } catch (_) {}

      // Try storage fallback
      final storagePoc = storage.pocDetails;
      name = _getNonNull(name, storagePoc?.pocName);
      designation = _getNonNull(designation, storagePoc?.pocDesignation);
      phone = _getNonNull(phone, storagePoc?.pocPhone);
      altPhone = _getNonNull(altPhone, storagePoc?.pocAlternatePhone);
      email = _getNonNull(email, storagePoc?.pocEmail);
    }

    _populateFields(name, designation, phone, altPhone, email);
  }

  String? _getNonNull(String? current, String? newVal) {
    if (current != null && current.isNotEmpty) return current;
    if (newVal != null && newVal.isNotEmpty) return newVal;
    return current;
  }

  void clearControllers() {
    nameController.clear();
    phoneController.clear();
    altPhoneController.clear();
    emailController.clear();
    otherDesignationController.clear();
    log("POC Controllers cleared after update");
  }

  void _populateFieldsFromObject(dynamic p) {
    if (p == null) return;
    
    // Logic for Partner PointOfContact (from ProfileModel.dart)
    if (p is partner.PointOfContact) {
      _populateFields(
        p.name, 
        p.relation, // Relation is used as designation in this UI
        p.phoneNumber, // Correct property name for partner
        p.alternativePhoneNumber, // Correct property name for partner
        p.email,
      );
    } 
    // Logic for Connector PocDetails (from PocModel.dart)
    else if (p is PocDetails) {
      _populateFields(
        p.pocName, 
        p.pocDesignation, 
        p.pocPhone, 
        p.pocAlternatePhone, 
        p.pocEmail,
      );
    }
    // Fallback for Map or other dynamic types
    else if (p is Map) {
      _populateFields(
        p['pocName'] ?? p['name'],
        p['pocDesignation'] ?? p['relation'] ?? p['designation'],
        p['pocPhone'] ?? p['phoneNumber'] ?? p['phone'],
        p['pocAlternatePhone'] ?? p['alternativePhoneNumber'] ?? p['alternativePhone'],
        p['pocEmail'] ?? p['email'],
      );
    }
  }

  void _populateFields(
    String? name,
    String? designation,
    String? phone,
    String? altPhone,
    String? email,
  ) {
    nameController.text = name ?? "";
    phoneController.text = phone ?? "";
    altPhoneController.text = altPhone ?? "";
    emailController.text = email ?? "";

    if (designation != null && designation.isNotEmpty) {
      final matchingOption = designationOptions.firstWhereOrNull(
        (option) => option.toLowerCase() == designation.toLowerCase(),
      );

      if (matchingOption != null) {
        selectedDesignation.value = matchingOption;
        showOtherDesignation.value = (matchingOption == 'Others');
      } else {
        selectedDesignation.value = 'Others';
        showOtherDesignation.value = true;
        otherDesignationController.text = designation;
      }
    } else {
      selectedDesignation.value = null;
      showOtherDesignation.value = false;
    }
  }

  Future<void> updatePOCDetails() async {
    isLoading.value = true;
    try {
      String designation = selectedDesignation.value ?? "";
      if (designation == 'Others') {
        designation = otherDesignationController.text.trim();
      }

      final Map<String, dynamic> body = {
        "pocName": nameController.text.trim(),
        "pocDesignation": designation,
        "pocPhone": phoneController.text.trim(),
        if (altPhoneController.text.trim().isNotEmpty)
          "pocAlternatePhone": altPhoneController.text.trim(),
        "pocEmail": emailController.text.trim(),
      };

      if (currentRole.value == 'connector') {
        final response = await _kycService.updatePOC(body);
        if (response.success == true) {
          Get.back(closeOverlays: true);
          SnackBars.successSnackBar(content: "POC details updated successfully");

          // ✅ Update local storage with the latest data from API
          myPref.setPersonaData(response.toJson());

          // ✅ Update local state in ConnectorProfileController for immediate UI update
          if (Get.isRegistered<ConnectorProfileController>()) {
            final cpController = Get.find<ConnectorProfileController>();

            // 1. Get the current and new profile JSONs
            final currentRaw = cpController.profileDatas.value?.toJson();
            final responseRaw = response.toJson();

            // 2. Prepare the POC data from the form
            final pocMap = {
              "pocName": nameController.text.trim(),
              "pocDesignation": designation,
              "pocPhone": phoneController.text.trim(),
              "pocAlternatePhone": altPhoneController.text.trim(),
              "pocEmail": emailController.text.trim(),
            };

            // 3. Patch the JSON structure for PocModel
            final Map<String, dynamic> targetJson = currentRaw ?? responseRaw;
            if (targetJson.containsKey('connector')) {
              final c = targetJson['connector'] ?? {};
              targetJson['connector'] = c is Map
                  ? Map<String, dynamic>.from(c)
                  : <String, dynamic>{};
              targetJson['connector']['pocDetails'] = pocMap;
            } else {
              targetJson['connector'] = {"pocDetails": pocMap};
            }

            final updatedPoc = PocModel.fromJson(targetJson);
            cpController.profileDatas.value = updatedPoc;

            // 4. Persist the patched profile
            myPref.setProfileDataM(targetJson);
          }

          // ✅ Update CommonController for global UI consistency
          if (Get.isRegistered<CommonController>()) {
            final common = Get.find<CommonController>();

            // We need a ProfileModel for commonController
            final currentCommonRaw = common.profileDataM.value.toJson();

            // Prepare POC map for ProfileModel's structure
            final pocMap = {
              "pocName": nameController.text.trim(),
              "pocDesignation": designation,
              "pocPhone": phoneController.text.trim(),
              "pocAlternatePhone": altPhoneController.text.trim(),
              "pocEmail": emailController.text.trim(),
            };

            if (currentCommonRaw.containsKey('connectorProfile')) {
              currentCommonRaw['connectorProfile'] ??= {};
              currentCommonRaw['connectorProfile']['pocDetails'] = pocMap;
            } else if (currentCommonRaw.containsKey('connector')) {
              currentCommonRaw['connector'] ??= {};
              currentCommonRaw['connector']['pocDetails'] = pocMap;
            } else {
              currentCommonRaw['connectorProfile'] = {"pocDetails": pocMap};
            }

            common.profileDataM.value = connector.ProfileModel.fromJson(currentCommonRaw);
            common.profileDataM.refresh();

            Get.back(closeOverlays: true);
            
            // 🚀 USER REQUEST: Only for connector
            common.clearProfileCache();
            clearControllers();
            common.fetchProfileData(forceRefresh: true);
          }
          
          SnackBars.successSnackBar(content: "POC details updated successfully");
        } else {
          SnackBars.errorSnackBar(content: "Failed to update POC details");
        }
      } else {
        final response = await _homeService.updatePOCDetails(
          profileID: storage.merchantID,
          pocName: nameController.text.trim(),
          pocDesignation: designation,
          pocPhone: phoneController.text.trim(),
          pocAlternatePhone: altPhoneController.text.trim(),
          pocEmail: emailController.text.trim(),
        );

        if (response != null && response['success'] == true) {
          // ✅ Update local profile caches immediately
          final common = Get.find<CommonController>();
          final merchantData = response['data']?['merchant'] ?? response['merchant'];
          
          if (merchantData != null) {
            // Store new data and update local state
            await common.updateLocalMerchantProfile(merchantData);
          }

          Get.back(closeOverlays: true);

          // Clear text controllers
          clearControllers();

          // Force fetch fresh profile data to ensure all UI is in sync
          common.fetchProfileData(forceRefresh: true);
          
          SnackBars.successSnackBar(content: 'POC updated successfully');
          
          // Refresh background controllers if they exist
          if (Get.isRegistered<merchant.ProfileController>()) {
            Get.find<merchant.ProfileController>().fetchProfileSummaryData(forceRefresh: true);
          }
        } else {
          SnackBars.errorSnackBar(content: "Failed to update POC details");
        }
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: "Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    otherDesignationController.dispose();
    phoneController.dispose();
    altPhoneController.dispose();
    emailController.dispose();
    super.onClose();
  }
}
