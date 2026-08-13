import "dart:developer";

import 'dart:io';

import 'package:construction_technect/app/core/utils/CommonConstant.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/widgets/commom_phone_field.dart';
import 'package:construction_technect/app/modules/CRM/lead/addLead/services/AddLeadService.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/merchant_profile_model.dart';
import 'package:image_picker/image_picker.dart';

class AddLeadController extends GetxController {
  final formKey = GlobalKey<FormState>();
  RxBool isLoading = false.obs;
  RxList leadMessages = [].obs;
  RxMap leadsSummary = {}.obs;
  RxBool isMock = false.obs;
  Rx<File?> selectedImage = Rx<File?>(null);
  VoidCallback? onLeadCreate;

  RxString selectedCustomerType = 'Company'.obs;
  final leadIdCtrl = TextEditingController();
  final connectorNameCtrl = TextEditingController();
  final connectorIdCtrl = TextEditingController();
  final connectorPhoneCtrl = TextEditingController();

  final customerNameCtrl = TextEditingController();
  final customerAddressCtrl = TextEditingController();
  final customerPhoneCtrl = TextEditingController();
  final emailIdCtrl = TextEditingController();

  final pocNameCtrl = TextEditingController();
  final pocPhoneCtrl = TextEditingController();

  final productNameCtrl = TextEditingController();
  final productCodeCtrl = TextEditingController();
  final mainCategoryCtrl = TextEditingController();
  final categoryCtrl = TextEditingController();
  final subCategoryCtrl = TextEditingController();

  final unitOfMeasureCtrl = TextEditingController();
  final productQtyCtrl = TextEditingController();
  final radiusCtrl = TextEditingController();
  final noteCtrl = TextEditingController();
  final eDateCtrl = TextEditingController();
  final referenceCtrl = TextEditingController();
  final referralPhoneCtrl = TextEditingController();
  final siteLocationCtrl = TextEditingController();
  final companyNameCtrl = TextEditingController();
  final gstNumberCtrl = TextEditingController();
  final companyAddressCtrl = TextEditingController();
  final companyPhoneCtrl = TextEditingController();

  RxString selectedSource = 'Field Marketing'.obs;

  final ImagePicker _picker = ImagePicker();

  void pickImageBottomSheet(BuildContext context) {
    Get.bottomSheet(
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
              title: Text("Camera", style: MyTexts.medium15.copyWith(color: MyColors.gray2E)),
              onTap: () {
                Get.back();
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo, color: MyColors.gray2E),
              title: Text("Gallery", style: MyTexts.medium15.copyWith(color: MyColors.gray2E)),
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

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile == null) return;
    final compressedFile = await CommonConstant().compressImage(File(pickedFile.path));
    selectedImage.value = File(compressedFile.path);
  }

  RxString customerPhone = "".obs;

  void onSubmit() {
    if (formKey.currentState!.validate()) {
      Get.toNamed(Routes.ADD_LEAD_PREVIEW);
    }
  }

  RxInt isValid = (-1).obs;
  RxString countryCode = "+91".obs;
  RxString numberError = "".obs;

  final mobileNumberController = TextEditingController();

  void openReferralBottomSheet() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 5,
              width: 50,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const Gap(16),
            Text("Referral", style: MyTexts.medium16),
            const Gap(24),
            TextFormField(
              controller: referenceCtrl,
              decoration: InputDecoration(
                hintText: "Name",
                hintStyle: MyTexts.regular14.copyWith(color: Colors.grey.shade400),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.blue.shade50),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
            const Gap(24),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => Get.back(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade200),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.cancel_presentation_outlined, size: 18),
                          const Gap(8),
                          Text("Cancel", style: MyTexts.medium14),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const Gap(20),
          ],
        ),
      ),
      backgroundColor: Colors.white,
      isScrollControlled: true,
    );
  }

  void openPhoneNumberBottomSheet() {
    final formKey = GlobalKey<FormState>();
    Get.bottomSheet(
      Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Gap(12),
              Center(
                child: Container(
                  height: 5,
                  width: 50,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const Gap(24),
              Text("Mobile Number", style: MyTexts.medium20.copyWith(color: Colors.black)),
              const Gap(5),
              CommonPhoneField(
                controller: mobileNumberController,
                focusNode: FocusNode(),
                isValid: isValid,
                customErrorMessage: numberError,
                onCountryCodeChanged: (code) {
                  countryCode.value = code;
                },
              ),
              const Gap(15),
              RoundedButton(
                buttonName: "Continue",
                onTap: () async {
                  isValid.value = -1;
                  numberError.value = "";

                  if (!formKey.currentState!.validate()) return;

                  final mobileNumber = mobileNumberController.text.trim();
                  await fetchInfoByNumber();

                  hideKeyboard();
                  customerPhone.value = mobileNumber;
                  connectorPhoneCtrl.text = customerPhone.value;

                  Get.back();
                },
              ),
              const Gap(10),
            ],
          ),
        ),
      ),
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ).whenComplete(() {
      FocusManager.instance.primaryFocus?.unfocus();
    });
  }

  RxBool isInfoLoad = false.obs;

  RxBool isCustomerIdVisible = false.obs;

  Future<void> fetchInfoByNumber({bool? isLoad}) async {
    try {
      isInfoLoad.value = isLoad ?? false;
      final result = await AddLeadServices().getIndoByNumber(
        number: mobileNumberController.text,
        countryCode: countryCode.value,
      );
      if (result.success == true) {
        if (result.data?.user != null) {
          connectorNameCtrl.text = "${result.data?.user?.firstName} ${result.data?.user?.lastName}";
          connectorIdCtrl.text = "${result.data?.user?.id}";
          isCustomerIdVisible.value = true;
          companyPhoneCtrl.text = result.data?.merchantProfile?.businessContactNumber ?? "";
          companyNameCtrl.text = result.data?.merchantProfile?.businessName ?? "";
          gstNumberCtrl.text =
              result.data?.user?.gstNumber ?? (result.data?.merchantProfile?.gstinNumber ?? "");
          siteLocationCtrl.text =
              (result.data?.siteLocations ?? [])
                  .where((e) => e.isDefault == true)
                  .map((e) => e.fullAddress)
                  .firstOrNull ??
              "";
        }
      }
      isInfoLoad.value = false;
    } catch (e) {
      if (kDebugMode) {
        log(e.toString());
      }
    } finally {
      isInfoLoad.value = false;
    }
  }

  Map<String, dynamic> buildLeadBody() {
    final merchantData = myPref.getMerchantProfileData();
    final connectorData = myPref.getProfileDataM(); // Connector profile often stored here
    final merchantProfileModel = MerchantProfileModel.fromJson(merchantData ?? {});

    return {
      "merchantProfileId": merchantProfileModel.merchant?.id ?? "",
      "leadId": leadIdCtrl.text,
      "productName": productNameCtrl.text,
      "productCode": "PC-${productCodeCtrl.text}".toUpperCase(),
      "connectorProfileId": connectorData?['id'] ?? "",
      "connectorName": connectorNameCtrl.text,
      "connectorId": connectorIdCtrl.text,
      "isCompany": selectedCustomerType.value != "Individual",
      "gstin": gstNumberCtrl.text,
      "quantity": num.tryParse(productQtyCtrl.text) ?? 0,
      "unit": unitOfMeasureCtrl.text,
      "companyName": companyNameCtrl.text,
      "email": emailIdCtrl.text,
      "phone": customerPhone.value,
      "location": customerAddressCtrl.text,
      "address": customerAddressCtrl.text,
      "deliveryDate": eDateCtrl.text,
      "priority": "high", // Defaulting to high as per requested payload example
      "customerName": customerNameCtrl.text,
      "industry": "Construction", // Fixed as per example
      "mainCategory": mainCategoryCtrl.text,
      "category": categoryCtrl.text,
      "subCategory": subCategoryCtrl.text,
      "referralName": referenceCtrl.text,
      "pocName": pocNameCtrl.text,
      "pocPhone": pocPhoneCtrl.text,
      "metadata": {},
      "source": "manual",
    };
  }

  Future<void> createLead() async {
    isLoading.value = true;

    try {
      final result = await AddLeadServices().addManualLead(data: buildLeadBody());

      if (result.success == true) {
        onLeadCreate?.call();
        Get.offNamed(Routes.ADD_LEAD_SUCCESS, arguments: {"leadId": leadIdCtrl.text});
      }
    } catch (e) {
      if (kDebugMode) {
        log(e.toString());
      }
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    if (Get.arguments != null) {
      onLeadCreate = Get.arguments["onLeadCreate"];
    }
  }

  Future<void> addLeadNote(String leadId, String note) async {
    isLoading.value = true;
    try {
      if (isMock.value) {
        await Future.delayed(const Duration(milliseconds: 500));
        SnackBars.successSnackBar(content: "MOCK: Note added successfully");
        return;
      }
      await AddLeadServices().addLeadNote(leadId: leadId, note: note);
      SnackBars.successSnackBar(content: "Note added successfully");
    } catch (e) {
      if (kDebugMode) {
        log(e.toString());
      }
      SnackBars.errorSnackBar(content: "Failed to add note: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateLeadStatus(String leadId, String status, String subStage) async {
    isLoading.value = true;
    try {
      if (isMock.value) {
        await Future.delayed(const Duration(milliseconds: 500));
        SnackBars.successSnackBar(content: "MOCK: Status updated successfully");
        return;
      }
      await AddLeadServices().updateLeadStatus(leadId: leadId, status: status, subStage: subStage);
      SnackBars.successSnackBar(content: "Status updated successfully");
    } catch (e) {
      if (kDebugMode) {
        log(e.toString());
      }
      SnackBars.errorSnackBar(content: "Failed to update status: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> assignLead(String leadId, String assignedUserId) async {
    isLoading.value = true;
    try {
      if (isMock.value) {
        await Future.delayed(const Duration(milliseconds: 500));
        SnackBars.successSnackBar(content: "MOCK: Lead assigned successfully");
        return;
      }
      await AddLeadServices().assignLead(leadId: leadId, assignedUserId: assignedUserId);
      SnackBars.successSnackBar(content: "Lead assigned successfully");
    } catch (e) {
      if (kDebugMode) {
        log(e.toString());
      }
      SnackBars.errorSnackBar(content: "Failed to assign lead: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addLeadFollowUp(String leadId, String followUpDate) async {
    isLoading.value = true;
    try {
      if (isMock.value) {
        await Future.delayed(const Duration(milliseconds: 500));
        SnackBars.successSnackBar(content: "MOCK: Follow-up date set successfully");
        return;
      }
      await AddLeadServices().addLeadFollowUp(leadId: leadId, followUpDate: followUpDate);
      SnackBars.successSnackBar(content: "Follow-up date set successfully");
    } catch (e) {
      if (kDebugMode) {
        log(e.toString());
      }
      SnackBars.errorSnackBar(content: "Failed to set follow-up date: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> convertToRFQ(String leadId) async {
    isLoading.value = true;
    try {
      if (isMock.value) {
        await Future.delayed(const Duration(milliseconds: 500));
        SnackBars.successSnackBar(content: "MOCK: Lead converted to RFQ successfully");
        return;
      }
      await AddLeadServices().convertToRFQ(leadId: leadId);
      SnackBars.successSnackBar(content: "Lead converted to RFQ successfully");
    } catch (e) {
      if (kDebugMode) {
        log(e.toString());
      }
      SnackBars.errorSnackBar(content: "Failed to convert lead to RFQ: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logLeadCall(String leadId) async {
    isLoading.value = true;
    try {
      if (isMock.value) {
        await Future.delayed(const Duration(milliseconds: 500));
        SnackBars.successSnackBar(content: "MOCK: Call logged successfully");
        return;
      }
      await AddLeadServices().logLeadCall(leadId: leadId);
      SnackBars.successSnackBar(content: "Call logged successfully");
    } catch (e) {
      if (kDebugMode) {
        log(e.toString());
      }
      SnackBars.errorSnackBar(content: "Failed to log call: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logLeadChat(String leadId) async {
    isLoading.value = true;
    try {
      if (isMock.value) {
        await Future.delayed(const Duration(milliseconds: 500));
        SnackBars.successSnackBar(content: "MOCK: Chat logged successfully");
        return;
      }
      await AddLeadServices().logLeadChat(leadId: leadId);
      SnackBars.successSnackBar(content: "Chat logged successfully");
    } catch (e) {
      if (kDebugMode) {
        log(e.toString());
      }
      SnackBars.errorSnackBar(content: "Failed to log chat: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logContactOutcome(String leadId, String outcome, String notes) async {
    isLoading.value = true;
    try {
      if (isMock.value) {
        await Future.delayed(const Duration(milliseconds: 500));
        SnackBars.successSnackBar(content: "MOCK: Communication outcome logged successfully");
        return;
      }
      await AddLeadServices().logContactOutcome(leadId: leadId, outcome: outcome, notes: notes);
      SnackBars.successSnackBar(content: "Communication outcome logged successfully");
    } catch (e) {
      if (kDebugMode) {
        log(e.toString());
      }
      SnackBars.errorSnackBar(content: "Failed to log outcome: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchLeadMessages(String leadId) async {
    isLoading.value = true;
    try {
      final result = await AddLeadServices().getLeadMessages(leadId: leadId);
      if (result is List) {
        leadMessages.assignAll(result);
      } else if (result != null && result['data'] is List) {
        leadMessages.assignAll(result['data']);
      }
    } catch (e) {
      if (kDebugMode) {
        log(e.toString());
      }
      SnackBars.errorSnackBar(content: "Failed to fetch messages: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendLeadMessage(String leadId, String content) async {
    isLoading.value = true;
    try {
      if (isMock.value) {
        await Future.delayed(const Duration(milliseconds: 500));
        SnackBars.successSnackBar(content: "MOCK: Message sent successfully");
        return;
      }
      await AddLeadServices().sendLeadMessage(leadId: leadId, content: content);
      await fetchLeadMessages(leadId);
    } catch (e) {
      if (kDebugMode) {
        log(e.toString());
      }
      SnackBars.errorSnackBar(content: "Failed to send message: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> qualifyLead(String leadId, String notes, String budget, String timeline) async {
    isLoading.value = true;
    try {
      if (isMock.value) {
        await Future.delayed(const Duration(milliseconds: 500));
        SnackBars.successSnackBar(content: "MOCK: Lead qualified successfully");
        return;
      }
      await AddLeadServices().qualifyLead(
        leadId: leadId,
        notes: notes,
        budget: budget,
        timeline: timeline,
      );
      SnackBars.successSnackBar(content: "Lead qualified successfully");
    } catch (e) {
      if (kDebugMode) {
        log(e.toString());
      }
      SnackBars.errorSnackBar(content: "Failed to qualify lead: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> convertLead(String leadId) async {
    isLoading.value = true;
    try {
      if (isMock.value) {
        await Future.delayed(const Duration(milliseconds: 500));
        SnackBars.successSnackBar(content: "MOCK: Lead converted successfully");
        return;
      }
      await AddLeadServices().convertLead(leadId: leadId);
      SnackBars.successSnackBar(content: "Lead converted successfully");
    } catch (e) {
      if (kDebugMode) {
        log(e.toString());
      }
      SnackBars.errorSnackBar(content: "Failed to convert lead: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> rejectLead(String leadId, String reason) async {
    isLoading.value = true;
    try {
      if (isMock.value) {
        await Future.delayed(const Duration(milliseconds: 500));
        SnackBars.successSnackBar(content: "MOCK: Lead rejected successfully");
        return;
      }
      await AddLeadServices().rejectLead(leadId: leadId, reason: reason);
      SnackBars.successSnackBar(content: "Lead rejected successfully");
    } catch (e) {
      if (kDebugMode) {
        log(e.toString());
      }
      SnackBars.errorSnackBar(content: "Failed to reject lead: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchLeadsSummary() async {
    isLoading.value = true;
    try {
      final result = await AddLeadServices().getLeadsSummary();
      if (result != null) {
        leadsSummary.value = result;
      }
    } catch (e) {
      if (kDebugMode) {
        log(e.toString());
      }
      SnackBars.errorSnackBar(content: "Failed to fetch summary: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
