import "dart:developer";

import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Connection/views/incoming_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Connection/views/outgoing_model.dart';

class ConnectionInboxController extends GetxController {
  RxBool isLoading = true.obs;
  RxBool isLoader = false.obs;
  RxList<IncomingConnection> incomingConnections = <IncomingConnection>[].obs;
  RxList<OutgoingConnection> outgoingConnections = <OutgoingConnection>[].obs;
  // RxList<Connection> filteredConnections = <Connection>[].obs;
  RxString searchQuery = ''.obs;
  // Rx<Statistics> statistics = Statistics().obs;
  RxInt selectedTabIndex = 0.obs;
  RxInt selectedSubTabIndex = 0.obs;
  final List<String> subTabOptions = ["All", "Approved", "Rejected", "Blocked"];

  final ApiManager apiManager = ApiManager();

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.microtask(() async {
        if (PermissionLabelUtils.canShow(PermissionKeys.connectionManager)) {
          await fetchIncomingConnections(isLoad: false);
          await fetchOutgoingConnections(isLoad: false);
        }
        isLoading.value = false;
      });
    });
  }

  Future<void> refreshData() async {
    await fetchIncomingConnections(isLoad: true);
    await fetchOutgoingConnections(isLoad: true);
  }

  Future<void> fetchIncomingConnections({String? status, bool? isLoad}) async {
    try {
      isLoader.value = isLoad ?? true;
      final Map<String, dynamic> params = {};
      if (status != null) {
        params['status'] = status;
      }
      final response = await apiManager.get(
        url: APIConstants.incomingConnectionInbox,
        params: params,
      );
      final connectionModel = IncomingConnectionsResponse.fromJson(response);
      incomingConnections.assignAll(connectionModel.connections);
      isLoader.value = false;
    } catch (e) {
      if (kDebugMode) {
        log(e.toString());
      }
    } finally {
      isLoader.value = false;
    }
  }

  Future<void> fetchOutgoingConnections({String? status, bool? isLoad}) async {
    try {
      isLoader.value = isLoad ?? true;
      final Map<String, dynamic> params = {};
      if (status != null) {
        params['status'] = status;
      }
      final response = await apiManager.get(
        url: APIConstants.outgoingConnectionInbox,
        params: params,
      );
      final connectionModel = OutgoingConnectionsResponse.fromJson(response);
      outgoingConnections.assignAll(connectionModel.connections);
      isLoader.value = false;
    } catch (e) {
      if (kDebugMode) {
        log(e.toString());
      }
    } finally {
      isLoader.value = false;
    }
  }

  void onTabChanged(int index) {
    selectedTabIndex.value = index;
    selectedSubTabIndex.value = 0; // Reset sub-tab when main tab changes
  }

  void onSubTabChanged(int index) {
    selectedSubTabIndex.value = index;
  }

  List<IncomingConnection> get filteredIncomingConnections {
    var list = incomingConnections.toList();

    // Filter by status
    String statusFilter = "pending";
    switch (selectedSubTabIndex.value) {
      case 0:
        statusFilter = "pending";
      case 1:
        statusFilter = "accepted";
      case 2:
        statusFilter = "rejected";
      case 3:
        statusFilter = "blocked";
    }

    list = list.where((c) => c.status == statusFilter).toList();

    // Filter by search query
    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      list = list.where((c) {
        final owner = c.connectorProfile?.owner ?? c.merchantProfile?.owner;
        final name = owner != null
            ? "${owner.firstName ?? ''} ${owner.lastName ?? ''}".toLowerCase()
            : (c.connectorProfile?.verificationDetails?.name ??
                    c.connectorProfile?.pocDetails?.pocName ??
                    c.merchantProfile?.businessName ??
                    "")
                .toLowerCase();
        return name.contains(query);
      }).toList();
    }

    return list;
  }

  List<OutgoingConnection> get filteredOutgoingConnections {
    var list = outgoingConnections.toList();

    // Filter by status
    String statusFilter = "pending";
    switch (selectedSubTabIndex.value) {
      case 0:
        statusFilter = "pending";
      case 1:
        statusFilter = "accepted";
      case 2:
        statusFilter = "rejected";
      case 3:
        statusFilter = "blocked";
    }

    list = list.where((c) => c.status == statusFilter).toList();

    // Filter by search query
    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      list = list.where((c) {
        final owner = c.connectorProfile?.owner ?? c.merchantProfile?.owner;
        final name = owner != null
            ? "${owner.firstName ?? ''} ${owner.lastName ?? ''}".toLowerCase()
            : (c.connectorProfile?.verificationDetails?.name ??
                    c.connectorProfile?.pocDetails?.pocName ??
                    c.merchantProfile?.businessName ??
                    "")
                .toLowerCase();
        return name.contains(query);
      }).toList();
    }

    return list;
  }

  void clearSearch() {
    searchQuery.value = '';
  }

  void searchConnections(String value) {
    searchQuery.value = value;
  }

  Future<void> acceptConnection(String connectionId) async {
    try {
      isLoader.value = true;
      final response = await apiManager.postObject(
        url: "${APIConstants.acceptReject}/accept",
        body: {"connectionId": connectionId},
      );

      if (response['success'] == true) {
        SnackBars.successSnackBar(content: 'Connection accepted successfully');
        await fetchIncomingConnections();
      } else {
        SnackBars.errorSnackBar(content: response['message'] ?? 'Failed to accept connection');
      }
    } catch (e) {
      log("Error accepting connection: $e");
    } finally {
      isLoader.value = false;
    }
  }

  Future<void> rejectConnection(String connectionId) async {
    try {
      isLoader.value = true;
      final response = await apiManager.postObject(
        url: "${APIConstants.acceptReject}/decline",
        body: {"connectionId": connectionId},
      );

      if (response['success'] == true) {
        SnackBars.successSnackBar(content: 'Connection declined successfully');
        await fetchIncomingConnections();
      } else {
        SnackBars.errorSnackBar(content: response['message'] ?? 'Failed to decline connection');
      }
    } catch (e) {
      log("Error declining connection: $e");
    } finally {
      isLoader.value = false;
    }
  }

  Future<void> removeConnection(String connectionId) async {
    try {
      isLoader.value = true;
      final response = await apiManager.postObject(
        url: "${APIConstants.acceptReject}/remove",
        body: {"connectionId": connectionId},
      );

      if (response['success'] == true) {
        SnackBars.successSnackBar(content: 'Connection removed successfully');
        await fetchIncomingConnections();
        await fetchOutgoingConnections();
      } else {
        SnackBars.errorSnackBar(content: response['message'] ?? 'Failed to remove connection');
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: 'Something went wrong');
    } finally {
      isLoader.value = false;
    }
  }

  Future<void> blockConnection(String connectionId) async {
    try {
      isLoader.value = true;
      final response = await apiManager.postObject(
        url: "${APIConstants.acceptReject}/block",
        body: {"connectionId": connectionId},
      );

      if (response['success'] == true) {
        SnackBars.successSnackBar(content: 'User blocked successfully');
        await fetchIncomingConnections();
        await fetchOutgoingConnections();
      } else {
        SnackBars.errorSnackBar(content: response['message'] ?? 'Failed to block user');
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: 'Something went wrong');
    } finally {
      isLoader.value = false;
    }
  }

  Future<void> withdrawRequest(String connectionId) async {
    try {
      isLoader.value = true;
      final response = await apiManager.postObject(
        url: APIConstants.connectionWithdrawRequest,
        body: {"connectionId": connectionId},
      );

      if (response['success'] == true) {
        SnackBars.successSnackBar(content: 'Connection withdrawn successfully');
        await fetchOutgoingConnections();
      } else {
        SnackBars.errorSnackBar(content: response['message'] ?? 'Failed to withdraw connection');
      }
    } catch (e) {
      log("Error withdrawing connection: $e");
    } finally {
      isLoader.value = false;
    }
  }
}
