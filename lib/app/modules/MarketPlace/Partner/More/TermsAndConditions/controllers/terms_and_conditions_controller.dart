import 'package:construction_technect/app/core/apiManager/api_manager.dart';
import 'package:get/get.dart';

class TermsAndConditionsController extends GetxController {
  final count = 0.obs;
  final isLoading = false.obs;
  final termsText = "".obs;
  final TermsService _service = TermsService();

  @override
  void onInit() {
    super.onInit();
    fetchTerms();
  }
  Future<void> fetchTerms() async {
    try {
      isLoading.value = true;

      final response = await _service.getTerms();

      termsText.value = response["data"] ?? "";
    } catch (e) {
      if (Get.context != null) {
        Get.snackbar("Error", e.toString());
      } else {
        print("Error: $e");
      }
    } finally {
      isLoading.value = false;
    }
  }


  void increment() => count.value++;
}
class TermsService {
  final ApiManager _apiManager = ApiManager();

  Future<dynamic> getTerms() async {
    try {
      final response = await _apiManager.get(
        url: "/v1/api/platform/legal/terms", // change if needed
      );

      return response;
    } catch (e, st) {
      throw Exception('Error in getTerms: $e , $st');
    }
  }
}