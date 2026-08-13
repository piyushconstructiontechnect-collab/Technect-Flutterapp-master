import 'dart:developer';

import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/services/HomeService.dart';

class ReferController extends GetxController {
  final suggestionController = TextEditingController();
  RxInt rating = 0.obs;
  RxBool isLoading = false.obs;

  final CommonController commonController = Get.find<CommonController>();
  final HomeService _homeService = Get.find<HomeService>();

  /// Records a successful share action to the backend and refreshes statistics
  Future<void> recordShare(String shareType) async {
    try {
      isLoading.value = true;
      final response = await _homeService.recordReferralShare(shareType);
      
      if (response != null && response['success'] == true) {
        log("✅ Share recorded successfully");
        // Update local count immediately for better UX before refresh
        final currentReferral = commonController.profileData.value.data?.referral;
        if (currentReferral != null) {
          currentReferral.totalReferrals = (currentReferral.totalReferrals ?? 0) + 1;
          commonController.profileData.refresh();
        }
      }
      
      // Always fetch fresh profile data to keep sync with DB
      await commonController.fetchProfileData(forceRefresh: true);
    } catch (e) {
      log("Error recording share: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
