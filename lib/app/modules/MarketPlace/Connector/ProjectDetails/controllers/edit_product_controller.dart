import 'dart:developer';
import 'dart:io';

import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/views/add_project_details.dert.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/services/connector_home_service.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ProjectDetails/models/connector_Project_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/AddressModel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class EditProductController extends GetxController {
  final ConnectorHomeService _homeService = Get.find<ConnectorHomeService>();

  final formKey = GlobalKey<FormState>();

  final TextEditingController pNameController = TextEditingController();
  final TextEditingController pAreaController = TextEditingController();
  final TextEditingController pDescController = TextEditingController();

  Rx<String?> selectedValue = Rx<String?>("Planning"); // Default status
  Rx<String?> selectedProjectType = Rx<String?>(null);
  Rx<String?> selectedFloors = Rx<String?>(null);

  String? editingProjectId;
  bool isFromSignup = false;

  final List<String> statusOptions = ["Planning", "In Progress", "Completed", "On Hold"];
  final List<String> projectTypeOptions = [
    "Residential",
    "Commercial",
    "Industrial",
    "Infrastructure",
  ];
  final List<String> floorOptions = List.generate(100, (index) => (index + 1).toString());

  RxList<PlatformFile> images = <PlatformFile>[].obs;
  RxList<ProjectFile> existingImages = <ProjectFile>[].obs;
  RxList<Address> userAddresses = <Address>[].obs;
  Rx<Address?> selectedAddress = Rx<Address?>(null);

  RxBool isLoading = false.obs;
  RxList<ConnectorProject> projects = <ConnectorProject>[].obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments is Map && Get.arguments['fromSignup'] == true) {
      isFromSignup = true;
    }
    // Remove the restrictive role check as this controller is specific to connector projects
    if (myPref.getToken().isNotEmpty && myPref.role.val == "connector") {
      initialFetch();
    }
  }

  Future<void> initialFetch() async {
    isLoading.value = true;
    try {
      await Future.wait([loadAddresses(showLoading: false), fetchProjects(showLoading: false)]);
    } catch (e) {
      log("Initial fetch error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  /// Load addresses: first from cache, then API if cache empty
  Future<void> loadAddresses({bool showLoading = true}) async {
    // Try cache first
    final cached = myPref.fetchAddressCache();
    if (cached != null && cached.isNotEmpty) {
      userAddresses.assignAll(cached);

      // Auto-select default if none selected
      if (selectedAddress.value == null) {
        selectedAddress.value =
            userAddresses.firstWhereOrNull((e) => e.isDefault == true) ?? userAddresses.first;
      }

      log("📦 Loaded ${cached.length} addresses from CACHE");
      return; // stop here, don't hit API
    }

    // Cache empty -> fetch from API
    await fetchAddresses(showLoading: showLoading);
  }

  /// Fetch from API and save to cache
  Future<void> fetchAddresses({bool showLoading = true}) async {
    if (showLoading) isLoading.value = true;

    try {
      final response = await _homeService.getAddress();
      final addresses = response.data?.addresses ?? [];

      userAddresses.assignAll(addresses);

      // ✅ If currently editing a project and address isn't set yet, try to set it from fresh data
      if (editingProjectId != null && selectedAddress.value == null && addresses.isNotEmpty) {
        // We'd ideally need the project object here, but we can at least try to find the match if we had the ID
        // Since we don't have the full project object here easily, we rely on the next call to populateEditForm usually.
        // But if populateEditForm was called while addresses were empty, it might have failed.
      }

      // Auto-select default only if NOT editing (to avoid overwriting the project's address)
      if (userAddresses.isNotEmpty && selectedAddress.value == null && editingProjectId == null) {
        selectedAddress.value =
            userAddresses.firstWhereOrNull((e) => e.isDefault == true) ?? userAddresses.first;
        log("Auto-selected address: ${selectedAddress.value?.id}");
      }

      // Save to cache
      myPref.saveAddressCache(addresses);
    } catch (e) {
      log("❌ Error fetching addresses: $e");
    } finally {
      if (showLoading) isLoading.value = false;
    }
  }

  Future<void> fetchProjects({bool showLoading = true, bool forceRefresh = false}) async {
    if (showLoading) isLoading.value = true;

    try {
      // =========================
      // ✅ STEP 1: CHECK CACHE (skip if forceRefresh)
      // =========================
      if (!forceRefresh) {
        final cachedProjects = myPref.getProjects();

        if (cachedProjects != null && cachedProjects.isNotEmpty) {
          log("📦 GET FROM CACHE");
          log("📦 Cached Raw cachedProjects Data: ${cachedProjects.length}");

          final cachedList = cachedProjects.map((e) => ConnectorProject.fromJson(e)).toList();

          projects.assignAll(cachedList);
          return; // 🚨 STOP API CALL
        }
      } else {
        // Clear stale cache before refreshing from API
        myPref.clearProjects();
        log("🗑️ Cache cleared — forcing API refresh");
      }

      // =========================
      // ❌ STEP 2: CALL API
      // =========================
      log("🌐 CALLING getProjects API");

      final response = await _homeService.getProjects();

      if (response.data.isEmpty) {
        log("⚠️ API returned empty data");
        return;
      }

      projects.assignAll(response.data);

      // =========================
      // 💾 STEP 3: SAVE CACHE
      // =========================
      final jsonList = response.data.map((e) => e.toJson()).toList();

      myPref.setProjects(jsonList);

      log("💾 PROJECTS SAVED TO CACHE");
    } catch (e) {
      log("❌ Error fetching projects: $e");

      SnackBars.errorSnackBar(content: "Failed to fetch projects. Please try again.");
    } finally {
      if (showLoading) isLoading.value = false;
    }
  }

  Future<void> pickImages() async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.image, allowMultiple: true);

      if (result != null) {
        if (images.length + result.files.length > 10) {
          SnackBars.errorSnackBar(content: "You can only select up to 10 images");
          return;
        }
        images.addAll(result.files);
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: "Error picking images: $e");
    }
  }

  Future<void> pickVideo() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.video,
      );

      if (result != null) {
        images.addAll(result.files);
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: "Error picking video: $e");
    }
  }

  Future<void> pickPDF() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null) {
        images.addAll(result.files);
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: "Error picking PDF: $e");
    }
  }

  void removeImage(int index) {
    images.removeAt(index);
  }

  void removeExistingImage(int index) {
    existingImages.removeAt(index);
  }

  Future<void> submitProject() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    if (selectedAddress.value == null) {
      SnackBars.errorSnackBar(content: "Please select an address");
      return;
    }

    isLoading.value = true;
    // Capture editingProjectId before any async work so finally block doesn't race
    final String? currentEditingId = editingProjectId;
    try {
      final Map<String, dynamic> fields = {
        "name": pNameController.text.trim(),
        "area": pAreaController.text.trim(),
        "addressId": selectedAddress.value!.id.toString(),
        "numberOfFloors": selectedFloors.value ?? "0",
        "projectType": selectedProjectType.value ?? "",
        "status": selectedValue.value ?? "Planning",
        "description": pDescController.text.trim(),
      };

      final List<MapEntry<String, String>> files = [];

      // ✅ Optimization: Download existing images in parallel to save time
      if (existingImages.isNotEmpty) {
        final downloadedFiles = await Future.wait(existingImages.map((img) => urlToFile(img.url)));
        for (final file in downloadedFiles) {
          files.add(MapEntry("files", file.path));
        }
      }

      // Append newly picked local images
      for (final image in images) {
        if (image.path != null) {
          files.add(MapEntry("files", image.path!));
        }
      }

      if (currentEditingId != null && currentEditingId.isNotEmpty) {
        final response = await _homeService.updateProject(
          projectId: currentEditingId,
          fields: fields,
          files: files,
        );

        if (response != null && response['success'] == true) {
          // ✅ Safety Check for the Null error
          ConnectorProject? updatedProject;
          if (response['data'] != null && response['data'] is Map<String, dynamic>) {
            updatedProject = ConnectorProject.fromJson(response['data']);
          }

          // 1. Ensure we have the local list loaded if it was empty for some reason
          if (projects.isEmpty) {
            final cached = myPref.getProjects();
            if (cached != null) {
              projects.assignAll(cached.map((e) => ConnectorProject.fromJson(e)).toList());
            }
          }

          // 2. Update the specific project in real-time list
          final index = projects.indexWhere(
            (p) => p.id == (updatedProject?.id ?? currentEditingId),
          );
          if (index != -1) {
            if (updatedProject != null) {
              projects[index] = updatedProject;
            } else {
              // Fallback: update local object with the fields we sent
              final p = projects[index];
              projects[index] = ConnectorProject(
                id: p.id,
                connectorProfileId: p.connectorProfileId,
                connectorProfile: p.connectorProfile,
                name: fields['name'] ?? p.name,
                code: p.code,
                area: fields['area'] ?? p.area,
                addressId: fields['addressId'] ?? p.addressId,
                address: selectedAddress.value != null
                    ? ConnectorProjectAddress.fromAddress(selectedAddress.value!)
                    : p.address,
                numberOfFloors: int.tryParse(fields['numberOfFloors'] ?? '0') ?? p.numberOfFloors,
                projectType: fields['projectType'] ?? p.projectType,
                status: fields['status'] ?? p.status,
                description: fields['description'] ?? p.description,
                comment: p.comment,
                approvalStatus: p.approvalStatus,
                images: p.images,
                isActive: p.isActive,
                createdAt: p.createdAt,
                updatedAt: p.updatedAt,
              );
            }
          } else if (updatedProject != null) {
            projects.add(updatedProject);
          }
          projects.refresh();

          // 3. ✅ Sync to local cache
          _updateCache();
        }
        SnackBars.successSnackBar(content: "Project updated successfully!");
      } else {
        final response = await _homeService.createProject(fields: fields, files: files);

        if (response != null && response['success'] == true) {
          final newProject = ConnectorProject.fromJson(response['data']);
          projects.add(newProject);
          projects.refresh();
          // ✅ Sync to local cache
          _updateCache();
        }
        SnackBars.successSnackBar(content: "Project created successfully!");
      }

      // Navigate back safely
      if (isFromSignup) {
        Get.offAllNamed(Routes.LOGIN);
      } else {
        // ✅ Navigate back to Profile page and refresh data
        Get.until((route) => route.settings.name == Routes.CONNECTOR_PROFILE || route.isFirst);
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: "Error: $e");
    } finally {
      isLoading.value = false;
      editingProjectId = null;
      images.clear(); // clear picked local files
      existingImages.clear(); // clear server images
    }
  }

  Future<File> urlToFile(String imageUrl) async {
    final response = await http.get(Uri.parse(imageUrl));
    final bytes = response.bodyBytes;

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg');

    await file.writeAsBytes(bytes);
    return file;
  }

  void resetForm() {
    editingProjectId = null;
    pNameController.clear();
    pAreaController.clear();
    pDescController.clear();
    selectedValue.value = "Planning";
    selectedProjectType.value = null;
    selectedFloors.value = null;
    selectedAddress.value = null;
    images.clear();
    existingImages.clear();
  }

  void populateEditForm(ConnectorProject project) {
    // Clear stale data from previous edit session
    images.clear();
    existingImages.clear();

    editingProjectId = project.id;
    pNameController.text = project.name;
    pAreaController.text = project.area;
    pDescController.text = project.description;
    existingImages.assignAll(project.images);

    // Safety checks for dropdown values
    selectedValue.value = statusOptions.contains(project.status)
        ? project.status
        : (project.status.isNotEmpty ? project.status : "Planning");

    selectedProjectType.value = projectTypeOptions.contains(project.projectType)
        ? project.projectType
        : (project.projectType.isNotEmpty ? project.projectType : null);

    selectedFloors.value = project.numberOfFloors > 0 ? project.numberOfFloors.toString() : null;

    if (project.addressId.isNotEmpty) {
      if (userAddresses.isNotEmpty) {
        try {
          selectedAddress.value = userAddresses.firstWhere(
            (a) => a.id.toString() == project.addressId,
          );
        } catch (e) {
          // If not found in current list, but addresses are loaded, keep as null or select first
          selectedAddress.value = null;
        }
      } else {
        // If addresses are not yet loaded, this will be null.
        // fetchAddresses should ideally retry this if necessary.
        selectedAddress.value = null;
      }
    } else {
      selectedAddress.value = null;
    }
  }

  Future<void> updateProject(String projectId) async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    if (selectedAddress.value == null) {
      SnackBars.errorSnackBar(content: "Please select an address");
      return;
    }

    isLoading.value = true;
    try {
      final Map<String, dynamic> fields = {
        "name": pNameController.text.trim(),
        "area": pAreaController.text.trim(),
        "addressId": selectedAddress.value!.id.toString(),
        "numberOfFloors": selectedFloors.value ?? "0",
        "projectType": selectedProjectType.value ?? "",
        "status": selectedValue.value ?? "Planning",
        "description": pDescController.text.trim(),
      };

      final List<MapEntry<String, String>> files = [];
      for (final image in images) {
        if (image.path != null) {
          files.add(MapEntry("files", image.path!));
        }
      }

      final response = await _homeService.updateProject(
        projectId: projectId,
        fields: fields,
        files: files,
      );

      if (response != null && response['success'] == true) {
        final updatedProject = ConnectorProject.fromJson(response['data']);
        final index = projects.indexWhere((p) => p.id == updatedProject.id);
        if (index != -1) {
          projects[index] = updatedProject;
          projects.refresh();
          // Sync cache
          _updateCache();
        }
      }

      Get.until((route) => route.settings.name == Routes.CONNECTOR_PROJECTS || route.isFirst);
      SnackBars.successSnackBar(content: "Project updated successfully!");
    } catch (e) {
      SnackBars.errorSnackBar(content: "Error updating project: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteProject(String projectId) async {
    isLoading.value = true;
    try {
      await _homeService.deleteProject(projectId);
      projects.removeWhere((p) => p.id == projectId);

      // ✅ Sync with AddProjectController if active
      if (Get.isRegistered<AddProjectController>()) {
        try {
          final other = Get.find<AddProjectController>();
          other.projects.removeWhere((p) => p.id == projectId);
          other.projects.refresh();
        } catch (e) {
          log("EditProductController: Failed to sync with AddProjectController: $e");
        }
      }

      _updateCache();
      SnackBars.successSnackBar(content: "Project deleted successfully");
    } catch (e) {
      SnackBars.errorSnackBar(content: "Failed to delete project: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleProjectActiveStatus(ConnectorProject project, bool isActive) async {
    try {
      final fields = {"isActive": isActive.toString()};
      await _homeService.updateProject(projectId: project.id, fields: fields);

      final index = projects.indexWhere((p) => p.id == project.id);
      if (index != -1) {
        projects[index] = ConnectorProject(
          id: project.id,
          connectorProfileId: project.connectorProfileId,
          connectorProfile: project.connectorProfile,
          name: project.name,
          code: project.code,
          area: project.area,
          addressId: project.addressId,
          address: project.address,
          numberOfFloors: project.numberOfFloors,
          projectType: project.projectType,
          status: project.status,
          description: project.description,
          comment: project.comment,
          approvalStatus: project.approvalStatus,
          images: project.images,
          isActive: isActive,
          createdAt: project.createdAt,
          updatedAt: project.updatedAt,
        );
        projects.refresh();
        _updateCache();
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: "Failed to update project status: $e");
    }
  }

  /// Helper to sync the current projects list to local storage
  void _updateCache() {
    final jsonList = projects.map((e) => e.toJson()).toList();
    myPref.setProjects(jsonList);
    log("💾 Local cache updated with ${projects.length} projects");
  }
}
