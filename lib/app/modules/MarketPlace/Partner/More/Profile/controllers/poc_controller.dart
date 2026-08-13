import "dart:developer";

import 'package:construction_technect/app/core/utils/app_validate.dart';
import 'package:construction_technect/app/core/utils/globals.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/utils/validation_utils.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/profile_model.dart'
    as connector;
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/ProfileModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/merchant_profile_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/services/HomeService.dart';

class PointOfContactController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final fNameController = TextEditingController();
  final emailController = TextEditingController();
  final designationController = TextEditingController();
  final numberController = TextEditingController();
  final alternativeNumberController = TextEditingController();

  final HomeService _homeService = Get.find<HomeService>();

  // Email validation state
  RxString emailError = "".obs;
  RxBool isEmailValidating = false.obs;
  RxString countryCode = "+91".obs;
  RxString numberError = "".obs;
  Rx<POC?>? pointOfContact = Rx<POC?>(null);
  @override
  void onInit() {
    super.onInit();
    loadPOC();
  }

  void loadPOC() {
    pointOfContact?.value = storage.pocDetails;
    fNameController.text = pointOfContact?.value?.pocName ?? "";
    emailController.text = pointOfContact?.value?.pocEmail ?? "";
    designationController.text = pointOfContact?.value?.pocDesignation ?? "";
    numberController.text = pointOfContact?.value?.pocPhone ?? "";
    alternativeNumberController.text =
        pointOfContact?.value?.pocAlternatePhone ?? "";
  }

  RxBool isLoading = false.obs;
  Future<void> validateEmailAvailability(String email) async {
    final formatError = Validate.validateEmail(email);
    if (formatError != null) {
      emailError.value = formatError;
      isEmailValidating.value = false;
      return;
    }
    // isEmailValidating.value = true;
    // final apiError = await Validate.validateEmailAsync(email);
    // emailError.value = apiError ?? "";
    //isEmailValidating.value = false;
  }

  Future<void> validateNumberAvailability(String number) async {
    final formatError = ValidationUtils.validateBusinessContactNumber(number);
    if (formatError != null) {
      numberError.value = formatError;
      return;
    }
    /* final error = await Validate.validateMobileNumberAsync(
      number,
      countryCode: countryCode.value,
    );
    numberError.value = error ?? ""; */
  }

  Future<void> updatePointOfContact() async {
    isLoading.value = true;

    try {
      final response = await _homeService.updatePOCDetails(
        profileID: storage.merchantID,
        pocName: fNameController.text.trim(),
        pocDesignation: designationController.text.trim(),
        pocPhone: numberController.text.trim(),
        pocAlternatePhone: alternativeNumberController.text.trim(),
        pocEmail: emailController.text.trim(),
      );

      if (response != null && response['success'] == true) {
        final newPocLocal = POC(
          pocName: fNameController.text.trim(),
          pocDesignation: designationController.text.trim(),
          pocPhone: numberController.text.trim(),
          pocAlternatePhone: alternativeNumberController.text.trim(),
          pocEmail: emailController.text.trim(),
        );

        pointOfContact?.value = newPocLocal;
        await storage.setPOC(newPocLocal);

        // ✅ Update all profile caches in CommonController for instant UI feedback
        if (Get.isRegistered<CommonController>()) {
          final common = Get.find<CommonController>();

          // update Partner Profile (profileData)
          final Map<String, dynamic>? rawPartner = myPref.getProfileData();
          if (rawPartner != null) {
            try {
              // Modify raw JSON to avoid model mutability issues
              if (rawPartner.containsKey('merchantProfile') ||
                  rawPartner.containsKey('data')) {
                final Map<String, dynamic> data =
                    rawPartner.containsKey('data') ? rawPartner['data'] : rawPartner;
                if (data['merchantProfile'] != null) {
                  data['merchantProfile']['pocDetails'] = newPocLocal.toJson();
                  data['merchantProfile']['pointOfContact'] = newPocLocal.toJson();
                }
              }
              myPref.setProfileData(rawPartner);
              common.profileData.value = ProfileModel.fromJson(rawPartner);
            } catch (e) {
              log("Error patching Partner POC JSON: $e");
            }
          }

          // update Merchant Profile (profileDataM)
          final Map<String, dynamic>? rawMerchant = myPref.getProfileDataM();
          if (rawMerchant != null) {
            try {
              if (rawMerchant['merchantProfile'] != null) {
                rawMerchant['merchantProfile']['pocDetails'] = newPocLocal.toJson();
              }
              myPref.setProfileDataM(rawMerchant);
              common.profileDataM.value =
                  connector.ProfileModel.fromJson(rawMerchant);
            } catch (e) {
              log("Error patching Merchant POC JSON: $e");
            }
          }
        }

        Get.back(result: true, closeOverlays: true);
        SnackBars.successSnackBar(
          content: "Successfully updated Point of Contact",
        );

        // Background refresh for extra safety
        myPref.clearProfileData();
        myPref.clearMerchantProfileData();
        try {
          Get.find<CommonController>().refreshProfile();
        } catch (e) {
          log("Failed to refresh common profile data: $e");
        }
      } else {
        SnackBars.errorSnackBar(content: "Point of Contact updation Failed");
      }
    } catch (e) {
      log(e.toString());
      SnackBars.errorSnackBar(content: "Point of Contact updation Failed");
      // ignore: avoid_print
    } finally {
      isLoading.value = false;
    }
  }
}
