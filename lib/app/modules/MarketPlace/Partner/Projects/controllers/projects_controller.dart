import 'dart:async';
import 'dart:developer';

import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/widgets/error_sheet.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ProjectDetails/models/connector_Project_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/category_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/dynamic_filter_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/main_category_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/services/HomeService.dart';
import 'package:get_storage/get_storage.dart';

class ProjectsController extends GetxController {
  final HomeService _homeService = Get.find<HomeService>();

  final RxInt selectedCategory = 0.obs;
  final RxInt selectedProjectType = 0.obs;
  final RxInt selectedNavIndex = 0.obs;
  final RxBool isGridView = false.obs;

  final RxList<MainCategoryData> mainCategories = <MainCategoryData>[].obs;
  final RxList<FullCategoryData> projectTypes = <FullCategoryData>[].obs;
  final RxList<ConnectorProject> projects = <ConnectorProject>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isProjectsLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasMoreData = true.obs;

  // Pagination state
  int _currentPage = 1;
  static const int _pageSize = 20;
  String _currentProjectType = '';

  final RxBool isConnecting = false.obs;
  final RxMap<String, String> connectionStatuses = <String, String>{}.obs;
  late GetStorage _storage;

  // Filtering state
  final Rx<ProjectFilter> activeFilter = ProjectFilter().obs;
  final TextEditingController searchTextController = TextEditingController();
  Timer? _searchDebounce;

  final RxList<DynamicFilterData> dynamicFilters = <DynamicFilterData>[].obs;
  final RxMap<String, String> dynamicFilterValues = <String, String>{}.obs;
  final RxBool isDynamicFiltersLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _storage = GetStorage();
    fetchInitialData();

    // Setup search listener
    searchTextController.addListener(_onSearchChanged);
  }

  @override
  void onClose() {
    searchTextController.dispose();
    _searchDebounce?.cancel();
    super.onClose();
  }

  void _onSearchChanged() {
    if (_searchDebounce?.isActive ?? false) _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      updateFilter(search: searchTextController.text);
    });
  }

  Future<void> fetchInitialData() async {
    try {
      isLoading.value = true;
      final moduleRes = await _homeService.getAllModules(mFor: "merchant");
      final connectorProjectsModule = moduleRes.data?.modules?.firstWhere(
        (m) => m.name == "Connector Projects",
        orElse: () => moduleRes.data!.modules!.first,
      );

      if (connectorProjectsModule != null && connectorProjectsModule.id != null) {
        final mainCatRes = await _homeService.getMainCategories(
          moduleID: connectorProjectsModule.id!,
        );
        mainCategories.assignAll(mainCatRes.data ?? []);

        if (mainCategories.isNotEmpty) {
          await onCategorySelected(0);
        }
      } else {
        log("⚠️ Connector Projects module not found in local hierarchy");
      }
    } catch (e, st) {
      log("Error fetching initial data from hierarchy: $e", stackTrace: st);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> onCategorySelected(int index) async {
    selectedCategory.value = index;
    final mainCat = mainCategories[index];
    projectTypes.clear();
    projects.clear();
    await fetchProjectTypes(mainCat.id);
  }

  Future<void> fetchProjectTypes(String mainCategoryId) async {
    try {
      isProjectsLoading.value = true;
      final res = await _homeService.getCategories(mainCatID: mainCategoryId);
      projectTypes.assignAll(res.data ?? []);

      if (projectTypes.isNotEmpty) {
        selectedProjectType.value = 0;
        final selectedType = projectTypes[0];
        if (selectedType.id != null) {
          fetchDynamicFilters(selectedType.id!);
        }
        await fetchProjects(selectedType.name ?? "", reset: true);
      } else {
        projects.clear();
        isProjectsLoading.value = false;
      }
    } catch (e, st) {
      log("Error fetching project types: $e", stackTrace: st);
      isProjectsLoading.value = false;
    }
  }

  void updateFilter({
    String? search,
    String? status,
    String? projectType,
    double? latitude,
    double? longitude,
    int? radiusInKm,
    Map<String, String>? filters,
    String? sortBy,
  }) {
    activeFilter.value = activeFilter.value.copyWith(
      search: search,
      status: status,
      projectType: projectType,
      latitude: latitude,
      longitude: longitude,
      radiusInKm: radiusInKm,
      filters: filters,
      sortBy: sortBy,
    );
    fetchProjects(projectType ?? _currentProjectType, reset: true);
  }

  void clearFilters() {
    searchTextController.clear();
    dynamicFilterValues.clear();
    activeFilter.value = ProjectFilter(projectType: _currentProjectType);
    fetchProjects(_currentProjectType, reset: true);
  }

  Future<void> fetchDynamicFilters(String categoryProductId) async {
    try {
      isDynamicFiltersLoading.value = true;
      dynamicFilters.clear();
      dynamicFilterValues.clear();

      final res = await _homeService.getDynamicFilters(categoryProductId: categoryProductId);
      if (res.success == true && res.data != null) {
        dynamicFilters.assignAll(res.data!);
      }
    } catch (e) {
      log("Error fetching dynamic filters: $e");
    } finally {
      isDynamicFiltersLoading.value = false;
    }
  }

  void updateDynamicFilter(String key, String value) {
    if (value.isEmpty) {
      dynamicFilterValues.remove(key);
    } else {
      dynamicFilterValues[key] = value;
    }

    // Immediately update the active filter with the current dynamic values
    updateFilter(filters: Map<String, String>.from(dynamicFilterValues));
  }

  /// Fetches projects with active filters.
  /// [reset] = true clears the list and starts from page 1.
  Future<void> fetchProjects(String type, {bool reset = false}) async {
    if (reset) {
      _currentPage = 1;
      _currentProjectType = type;
      // Also update projectType in filter
      activeFilter.value = activeFilter.value.copyWith(projectType: type);
      projects.clear();
      hasMoreData.value = true;
      isProjectsLoading.value = true;
    } else {
      if (isLoadingMore.value || !hasMoreData.value) return;
      isLoadingMore.value = true;
    }

    try {
      final res = await _homeService.getMarketplaceProjects(
        filter: activeFilter.value,
        // page: _currentPage,
        // limit: _pageSize,
      );
      final newItems = res.data;

      if (reset) {
        projects.assignAll(newItems);
      } else {
        projects.addAll(newItems);
      }
      _checkConnectionStatuses(newItems);

      hasMoreData.value = newItems.length >= _pageSize;
      if (newItems.isNotEmpty) _currentPage++;
    } catch (e, st) {
      log("Error fetching projects: $e", stackTrace: st);
    } finally {
      isProjectsLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  void onProjectTypeSelected(int index) {
    selectedProjectType.value = index;
    final selectedType = projectTypes[index];

    if (selectedType.id != null) {
      fetchDynamicFilters(selectedType.id!);
    }

    fetchProjects(selectedType.name ?? "", reset: true);
  }

  /// Call this when the user scrolls near the bottom of the list.
  void loadMore() {
    if (!isLoadingMore.value && hasMoreData.value && !isProjectsLoading.value) {
      fetchProjects(_currentProjectType);
    }
  }

  void _checkConnectionStatuses(List<ConnectorProject> newProjects) {
    for (final project in newProjects) {
      final String? status = _storage.read('connection_status_${project.id}');
      if (status != null) {
        connectionStatuses[project.id] = status;
      }
    }
  }

  void showConnectConfirmationDialog(ConnectorProject project, BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text("Request Connection"),
        content: Text(
          "Are you sure you want to connect for ${project.connectorProfile?.displayName}?",
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
            },
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1B2F62),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              Get.back();
              _requestConnection(project);
            },
            child: const Text("Yes, Connect", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _requestConnection(ConnectorProject project) async {
    isConnecting.value = true;
    try {
      final response = await _homeService.requestConnection(project.connectorProfileId);

      if (response != null && response['success'] == true) {
        connectionStatuses[project.id] = 'Requested';
        _storage.write('connection_status_${project.id}', 'Requested');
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
          _saveStatus(project.id, 'Requested');
          _showAlreadyPendingDialog();
        } else {
          showErrorSheet(msg);
        }
      }
    } catch (e) {
      final errorMsg = e.toString().toLowerCase();
      if (errorMsg.contains("already pending") || errorMsg.contains("already requested")) {
        _saveStatus(project.id, 'Requested');
        _showAlreadyPendingDialog();
      } else {
        showErrorSheet("Failed to send connection request. Please try again.");
      }
    } finally {
      isConnecting.value = false;
    }
  }

  void _saveStatus(String id, String status) {
    connectionStatuses[id] = status;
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text("OK", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
