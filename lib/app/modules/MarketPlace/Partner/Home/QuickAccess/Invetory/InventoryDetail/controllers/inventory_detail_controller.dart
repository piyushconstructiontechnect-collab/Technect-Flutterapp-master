import 'dart:convert';
import 'dart:developer';

import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/QuickAccess/Invetory/model/inventory_item_model.dart';
import 'package:http/http.dart' as http;

class InventoryDetailController extends GetxController {
  late InventoryItem item;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    final arguments = Get.arguments as Map<String, dynamic>?;
    if (arguments != null && arguments.containsKey('item')) {
      item = arguments['item'] as InventoryItem;
    } else {
      item = InventoryItem(); // Fallback empty item
    }
  }

  /// Navigate to AddProductView in edit mode (pre-filled with current item).
  void onEditItem() {
    Get.toNamed(Routes.ADD_PRODUCT, arguments: {'isEdit': true, 'product': item.toProduct()})?.then(
      (result) {
        if (result == true) {
          // The update was successful — go back to the list so it refreshes
          Get.back(result: true);
        }
      },
    );
  }

  /// Delete this inventory item via PATCH setting isAvailable=false or DELETE endpoint.
  Future<void> onDeleteItem() async {
    if (item.id == null) {
      SnackBars.errorSnackBar(content: 'Cannot delete: item ID missing');
      return;
    }
    isLoading.value = true;
    try {
      final token = myPref.getToken();
      final url = Uri.parse(
        '${ApiManager.baseUrl}${APIConstants.merchantInventoryProductCreate}/${item.id}',
      );
      final response = await http.delete(
        url,
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      );
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200 && body['success'] == true) {
        SnackBars.successSnackBar(content: 'Item deleted successfully');
        // Get.back(); // go back to inventory list
      } else {
        SnackBars.errorSnackBar(content: body['message'] as String? ?? 'Failed to delete item');
      }
    } catch (e) {
      log('Error deleting item: $e');
      SnackBars.errorSnackBar(content: 'Error: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
