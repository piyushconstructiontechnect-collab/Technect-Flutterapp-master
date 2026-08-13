import 'package:construction_technect/app/modules/MarketPlace/Partner/More/PrivacyPolicy/service/PrivacyPolicy_service.dart';
import 'package:get/get.dart';

class PrivacyPolicyController extends GetxController {
  final isLoading = false.obs;
  final privacyText = "".obs;
  final PrivacyPolicyService _service = PrivacyPolicyService();

  @override
  void onInit() {
    super.onInit();
    fetchPrivacy();
  }
  Future<void> fetchPrivacy() async {
    try {
      isLoading.value = true;

      final response = await _service.getPrivacyPolicy();

      privacyText.value = response["data"] ?? "";
    } catch (e) {
      Get.snackbar("Error", e.toString());
    } finally {
      isLoading.value = false;
    }
  }


}
