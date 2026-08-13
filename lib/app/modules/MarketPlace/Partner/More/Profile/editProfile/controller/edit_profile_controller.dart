import 'dart:developer';
import 'dart:io';

import 'package:construction_technect/app/core/utils/CommonConstant.dart';
import 'package:construction_technect/app/core/utils/app_validate.dart';
import 'package:construction_technect/app/core/utils/globals.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/services/HomeService.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/Profile/controllers/profile_controller.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart';

class EditProfileControllerr extends GetxController {
  final formKey = GlobalKey<FormState>();

  final businessNameController = TextEditingController();
  final businessWebsiteController = TextEditingController();
  final gstNumberController = TextEditingController();
  final businessEmailController = TextEditingController();
  final businessContactController = TextEditingController();
  final alternativeContactController = TextEditingController();
  final yearsInBusinessController = TextEditingController();
  final projectsCompletedController = TextEditingController();
  final addressContoller = TextEditingController();

  final scrollController = ScrollController();

  final isLoading = false.obs;
  RxString emailError = "".obs;
  RxString websiteError = "".obs;
  RxBool isEmailValidating = false.obs;
  RxBool isNumValidating = false.obs;
  RxString numberError = "".obs;

  RxString filePath = "".obs;
  RxString businessHours = "".obs;
  RxList<Map<String, dynamic>> businessHoursData = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    // 🚀 NEW: Prefer arguments for exact data synchronization
    if (Get.arguments != null) {
      _populateFieldsFromObject(Get.arguments);
    } else {
      _populateExistingData();
    }
  }

  void _populateFieldsFromObject(dynamic merchant) {
    if (merchant == null) return;
    try {
      // Handle both model and Map
      final name = (merchant is Map) ? merchant['businessName'] : merchant.businessName;
      final website = (merchant is Map) ? (merchant['businessWebsite'] ?? merchant['website']) : merchant.businessWebsite;
      final gstin = (merchant is Map) ? merchant['gstinNumber'] : merchant.gstinNumber;
      final email = (merchant is Map) ? merchant['businessEmail'] : merchant.businessEmail;
      final phone = (merchant is Map) ? merchant['businessContactNumber'] : merchant.businessContactNumber;
      final altPhone = (merchant is Map) ? merchant['alternativeBusinessContactNumber'] : merchant.alternativeBusinessContactNumber;
      final year = (merchant is Map) ? merchant['yearsInBusiness']?.toString() : merchant.yearsInBusiness?.toString();
      final addr = (merchant is Map) ? merchant['businessAddress'] : merchant.businessAddress;
      final logo = (merchant is Map) ? merchant['merchantLogo'] : merchant.merchantLogo;

      businessNameController.text = name ?? "";
      businessWebsiteController.text = website ?? "";
      gstNumberController.text = gstin ?? "";
      businessEmailController.text = email ?? "";
      businessContactController.text = phone ?? "";
      alternativeContactController.text = altPhone ?? "";
      yearsInBusinessController.text = year ?? "";
      addressContoller.text = addr ?? "";
      filePath.value = logo ?? "";
    } catch (e) {
      log("Error populating from arguments: $e");
    }
  }

  void _populateExistingData() {
    try {
      final cont = Get.find<ProfileController>();
      final bm = cont.businessModel.value;

      filePath.value = bm.image ?? "";
      businessNameController.text = bm.businessName ?? "";
      gstNumberController.text = bm.gstinNumber ?? storage.getNumber;
      businessEmailController.text = bm.businessEmail ?? "";
      businessWebsiteController.text = bm.website ?? "";
      businessContactController.text = bm.businessContactNumber ?? "";
      alternativeContactController.text = bm.alternativeBusinessEmail ?? "";
      yearsInBusinessController.text = bm.year ?? "";
    } catch (e) {
      log("Error populating data: $e");
    }
  }

  void nextStep() {
    if (Get.find<ProfileController>().selectedImage.value != null ||
        Get.find<ProfileController>().image.value.isNotEmpty) {
      Get.find<ProfileController>().businessModel.value = BusinessModel(
        businessContactNumber: businessContactController.text.trim(),
        businessEmail: businessEmailController.text.trim(),
        businessName: businessNameController.text.trim(),
        year: yearsInBusinessController.text.trim(),
        alternativeBusinessEmail: alternativeContactController.text.trim(),
        gstinNumber: gstNumberController.text.trim(),
        website: businessWebsiteController.text.trim(),
        address: addressContoller.text.trim(),
        image: Get.find<ProfileController>().selectedImage.value != null
            ? Get.find<ProfileController>().selectedImage.value?.path
            : Get.find<ProfileController>().image.value,
      );
      log("AlternativeContactController : ${alternativeContactController.text}");
      Get.find<ProfileController>().businessModel.refresh();
      Get.back();
    } else {
      SnackBars.errorSnackBar(content: "Please add the Business Logo");
    }
  }

  void updateProfile() {
    nextStep();
  }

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
    final pickedFile = await Get.find<ProfileController>().picker.pickImage(source: source);
    if (pickedFile == null) return;
    final compressedFile = await CommonConstant().compressImage(File(pickedFile.path));
    Get.find<ProfileController>().selectedImage.value = File(compressedFile.path);
    filePath.value = compressedFile.path;
  }

  Future<void> validateEmailAvailability() async {
    final email = businessEmailController.text.trim().toLowerCase();
    final profileCont = Get.find<ProfileController>();

    // Skip check if same as existing business email or primary user email
    final existingBizEmail = (profileCont.businessModel.value.businessEmail ?? "")
        .toLowerCase()
        .trim();
    final primaryUserEmail = profileCont.userEmail.toLowerCase().trim();

    if (email == existingBizEmail || email == primaryUserEmail) {
      emailError.value = "";
      return;
    }

    isEmailValidating.value = true;
    emailError.value = await Validate.validateEmailAsync(email) ?? "";
    isEmailValidating.value = false;
  }

  Future<void> validateNumAvailability() async {
    final num = businessContactController.text.trim();
    final profileCont = Get.find<ProfileController>();

    // Normalize entered number
    String normEntered = num.replaceAll(RegExp(r'\D'), '');
    if (normEntered.length > 10) {
      normEntered = normEntered.substring(normEntered.length - 10);
    }

    // Normalize existing business number
    final existingBizNum = profileCont.businessModel.value.businessContactNumber ?? "";
    String normBiz = existingBizNum.replaceAll(RegExp(r'\D'), '');
    if (normBiz.length > 10) {
      normBiz = normBiz.substring(normBiz.length - 10);
    }

    // Normalize primary user phone
    final primaryUserPhone = profileCont.userPhone;
    String normPrimary = primaryUserPhone.replaceAll(RegExp(r'\D'), '');
    if (normPrimary.length > 10) {
      normPrimary = normPrimary.substring(normPrimary.length - 10);
    }

    // Skip availability check if number matches any of user's own numbers
    if (normEntered.isNotEmpty && (normEntered == normBiz || normEntered == normPrimary)) {
      numberError.value = "";
      return;
    }

    isNumValidating.value = true;
    numberError.value = await Validate.validateMobileNumberAsync(num) ?? "";
    isNumValidating.value = false;
  }

  Future<void> validateUrlAvailability() async {
    // Current implementation is a placeholder
  }

  final HomeService _homeService = Get.find<HomeService>();
  Future<String?> updateMetrcis() async {
    try {
      isLoading.value = true;
      log(basename(filePath.value));
      final response = await _homeService.updateBizMetrics(
        profileID: storage.merchantID,
        bizName: businessNameController.text.trim(),
        bizType: "Manufacturer",
        bizEmail: businessEmailController.text.trim(),
        bizPhone: businessContactController.text.trim(),
        alternateBizPhone: alternativeContactController.text.trim(),
        businessWebsite: businessWebsiteController.text.trim(),
        yearOfEstablish: yearsInBusinessController.text.trim(),
        fileName: filePath.value,
      );
      if (response != null && response['success'] == true) {
        final common = Get.find<CommonController>();
        
        // 🚀 USER REQUEST: Clear cache to force fresh fetch sync
        common.clearProfileCache();

        final merchantData = response['data']?['merchant'] ?? response['merchant'];
        if (merchantData != null) {
          await common.updateLocalMerchantProfile(merchantData);
        }

        isLoading.value = false;
        Get.back(closeOverlays: true);
        
        // Clear current form state AFTER going back
        clearControllers();

        // Background refresh without blocking navigation
        common.fetchProfileData(forceRefresh: true);
        if (Get.isRegistered<ProfileController>()) {
          Get.find<ProfileController>().fetchProfileSummaryData(forceRefresh: true);
        }

        SnackBars.successSnackBar(content: 'Metrics update successful');
      } else {
        SnackBars.errorSnackBar(content: 'Error in metrics update');
        return "Error in metrics update";
      }
    } catch (e) {
      log('Error updating metrics: $e');
      SnackBars.errorSnackBar(content: 'Error updating metrics. Please try again.');
    } finally {
      isLoading.value = false;
    }
    return null;
  }

  void clearControllers() {
    businessNameController.clear();
    businessWebsiteController.clear();
    gstNumberController.clear();
    businessEmailController.clear();
    businessContactController.clear();
    alternativeContactController.clear();
    yearsInBusinessController.clear();
    projectsCompletedController.clear();
    addressContoller.clear();
    log("Business Metrics Controllers cleared");
  }
}
