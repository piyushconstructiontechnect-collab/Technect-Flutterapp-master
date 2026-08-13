import 'dart:developer';

import 'package:construction_technect/app/core/widgets/error_sheet.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ProjectDetails/models/connector_Project_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/services/HomeService.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ProjectDetailController extends GetxController {
  final HomeService _homeService = Get.find<HomeService>();
  final isLoading = false.obs;
  final Rxn<ConnectorProject> project = Rxn<ConnectorProject>();

  final RxBool isConnecting = false.obs;
  final RxString connectionStatus = 'Connect'.obs;
  late GetStorage _storage;

  @override
  void onInit() {
    super.onInit();
    _storage = GetStorage();
    final String? id = Get.arguments?['id'];
    if (id != null) {
      _checkLocalConnectionStatus(id);
      fetchProjectDetail(id);
    }
  }

  void _checkLocalConnectionStatus(String id) {
    final String? status = _storage.read('connection_status_$id');
    if (status != null) {
      connectionStatus.value = status;
    }
  }

  void showConnectConfirmationDialog() {
    final proj = project.value;
    if (proj == null) return;

    Get.dialog(
      AlertDialog(
        title: const Text("Request Connection"),
        content: Text(
          "Are you sure you want to connect for ${proj.connectorProfile?.displayName}",
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1B2F62),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              Get.back();
              _requestConnection();
            },
            child: const Text(
              "Yes, Connect",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _requestConnection() async {
    final proj = project.value;
    if (proj == null) return;

    isConnecting.value = true;
    try {
      final response = await _homeService.requestConnection(
        proj.connectorProfileId,
      );

      if (response != null && response['success'] == true) {
        connectionStatus.value = 'Requested';
        _storage.write('connection_status_${proj.id}', 'Requested');
        Get.snackbar(
          "Success",
          "Connection request sent successfully",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade50,
        );
      } else {
        final msg = response?['message'] ?? "Failed to request connection";
        if (msg.toString().toLowerCase().contains("already pending") ||
            msg.toString().toLowerCase().contains("requested")) {
          _saveStatus(proj.id, 'Requested');
          _showAlreadyPendingDialog();
        } else {
          showErrorSheet(msg);
        }
      }
    } catch (e) {
      final errorMsg = e.toString().toLowerCase();
      if (errorMsg.contains("already pending") ||
          errorMsg.contains("already requested")) {
        _saveStatus(proj.id, 'Requested');
        _showAlreadyPendingDialog();
      } else {
        showErrorSheet("Failed to send connection request. Please try again.");
      }
    } finally {
      isConnecting.value = false;
    }
  }

  void _saveStatus(String id, String status) {
    connectionStatus.value = status;
    _storage.write('connection_status_$id', status);
  }

  void _showAlreadyPendingDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Connection Status"),
        content: const Text("Your connection is all ready pending"),
        actions: [
          ElevatedButton(
            onPressed: () => Get.back(),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1B2F62),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text("OK", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> fetchProjectDetail(String id) async {
    isLoading.value = true;
    try {
      final result = await _homeService.getProjectDetail(id);
      if (result != null) {
        project.value = result;
      }
    } catch (e) {
      log("Error fetching project detail: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
