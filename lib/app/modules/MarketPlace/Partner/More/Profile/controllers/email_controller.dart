import 'dart:developer';

import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/Profile/models/email_activity_model.dart';

class EmailController extends GetxController {
  RxList<EmailActivityData> emailActivityList = <EmailActivityData>[].obs;
  RxBool isLoading = false.obs;
  
  // Access global mock mode from CommonController
  RxBool get useMockData {
    return Get.find<CommonController>().isMockMode;
  }

  @override
  void onInit() {
    super.onInit();
    fetchEmailActivity();
  }

  Future<void> fetchEmailActivity() async {
    isLoading.value = true;
    try {
      if (useMockData.value) {
        await Future.delayed(const Duration(milliseconds: 800));
        emailActivityList.assignAll([
          EmailActivityData(
            id: "1",
            subject: "New login from Chrome",
            description: "Location: Mumbai, IP: 103.21.12.5",
            timestamp: "March 2025",
            device: "Windows",
            location: "Mumbai",
          ),
          EmailActivityData(
            id: "2",
            subject: "Password changed",
            description: "Your password was recently updated",
            timestamp: "March 2025",
            device: "Android",
            location: "Bangalore",
          ),
          EmailActivityData(
            id: "3",
            subject: "Account recovery email",
            description: "Requested account recovery",
            timestamp: "Feb 2025",
            device: "Web",
            location: "Delhi",
          ),
        ]);
      } else {
        final response = await ApiManager().get(url: APIConstants.recentEmails);
        final model = EmailActivityModel.fromJson(response);
        if (model.success == true && model.data != null) {
          emailActivityList.assignAll(model.data!);
        }
      }
    } catch (e) {
      log("Error fetching email activity: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Map<String, List<EmailActivityData>> get groupedEmails {
    final Map<String, List<EmailActivityData>> grouped = {};
    for (final activity in emailActivityList) {
      final month = activity.timestamp ?? "Recent";
      if (!grouped.containsKey(month)) {
        grouped[month] = [];
      }
      grouped[month]!.add(activity);
    }
    return grouped;
  }
}
