import 'dart:developer';
import 'dart:io';

import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/widgets/common_dropdown.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/services/connector_home_service.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ProjectDetails/controllers/edit_product_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ProjectDetails/models/connector_Project_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/AddressModel.dart';
import 'package:image_picker/image_picker.dart';

class AddProjectScreen extends GetView<AddProjectController> {
  const AddProjectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Obx(
          () => Text(
            controller.isEdit.value ? "Update Project" : "Add Project",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black),
          ),
        ),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// ✅ Image Upload Row
              Obx(
                () => Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: controller.pickImage,
                      child: Container(
                        width: 25.w,
                        height: 15.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Icon(Icons.add_rounded, size: 28, color: Colors.grey.shade500),
                      ),
                    ),
                    SizedBox(width: 2.w),
                    if (controller.selectedImages.isNotEmpty ||
                        controller.existingImages.isNotEmpty)
                      Expanded(
                        child: SizedBox(
                          height: 15.h,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount:
                                controller.existingImages.length + controller.selectedImages.length,
                            itemBuilder: (context, index) {
                              // Render existing network images first
                              if (index < controller.existingImages.length) {
                                final imageUrl = controller.existingImages[index].url;
                                return Container(
                                  width: 25.w,
                                  margin: EdgeInsets.only(right: 2.w),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.grey.shade200),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: CachedNetworkImage(
                                      imageUrl: imageUrl,
                                      fit: BoxFit.cover,
                                      errorWidget: (context, url, error) => const Icon(Icons.error),
                                    ),
                                  ),
                                );
                              }

                              // Render newly selected local files
                              final localIndex = index - controller.existingImages.length;
                              return Container(
                                width: 25.w,
                                margin: EdgeInsets.only(right: 2.w),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.grey.shade200),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.file(
                                    controller.selectedImages[localIndex],
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "(Optional)",
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                            ),
                            SizedBox(height: 0.5.h),
                            Text(
                              "Upload up to 10 PNG/JPEG images.\n(max 3MB each)",
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade500,
                                height: 1.5,
                              ),
                            ),
                            SizedBox(height: 0.5.h),
                            Text(
                              "Recommended: 1024×1024 pixels.",
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              SizedBox(height: 2.h),

              _buildLabel("Project Name", isRequired: true),
              _buildTextField(
                hint: "Enter project name",
                controller: controller.projectNameController,
                validator: (val) => val!.isEmpty ? "Please enter project name" : null,
              ),
              SizedBox(height: 1.5.h),

              _buildLabel("Project Code"),
              _buildTextField(
                hint: "Enter project code",
                controller: controller.projectCodeController,
                validator: (val) => val!.isEmpty ? "Please enter project code" : null,
              ),
              SizedBox(height: 1.5.h),

              _buildLabel("Project Area", isRequired: true),
              _buildTextField(
                hint: "Enter project area",
                controller: controller.projectAreaController,
                validator: (val) => val!.isEmpty ? "Please enter project area" : null,
              ),
              SizedBox(height: 1.5.h),

              CommonDropdown<Address>(
                hintText: "Select Project Address",
                headerText: "Project Address",
                headerAction: GestureDetector(
                  onTap: () async {
                    await Get.toNamed(Routes.ADD_DELIVERY_ADDRESS);
                    controller.fetchAddresses();
                  },
                  child: Text(
                    "+ Add New",
                    style: MyTexts.medium13.copyWith(color: MyColors.primary),
                  ),
                ),
                validator: (val) => (val == null) ? "Please select address" : null,
                items: controller.userAddresses,
                selectedValue: controller.selectedAddress,
                itemLabel: (item) => "${item.addressLine1}, ${item.city}",
                onChanged: (address) {
                  if (kDebugMode) {
                    print("Address Selected: ${address?.id}");
                  }
                },
              ),
              const Gap(16),

              CommonDropdown<String>(
                hintText: "Select Floors",
                headerText: "No. of Floors",
                items: controller.floorsList,
                selectedValue: controller.selectedFloors,
                itemLabel: (item) => item,
                validator: (val) =>
                    (val == null || val.isEmpty) ? "Please select number of floors" : null,
              ),
              const Gap(16),

              CommonDropdown<String>(
                hintText: "Select Type",
                headerText: "Project Type",
                items: controller.projectTypeList,
                selectedValue: controller.selectedProjectType,
                itemLabel: (item) => item,
                validator: (val) =>
                    (val == null || val.isEmpty) ? "Please select project type" : null,
              ),
              const Gap(16),

              CommonDropdown<String>(
                hintText: "Select Status",
                headerText: "Project Status",
                items: controller.projectStatusList,
                selectedValue: controller.selectedProjectStatus,
                itemLabel: (item) => item,
                validator: (val) =>
                    (val == null || val.isEmpty) ? "Please select project status" : null,
              ),
              const Gap(16),

              _buildLabel("Description(Optional)"),
              _buildTextField(
                hint: "Description(Optional)",
                controller: controller.descriptionController,
                maxLines: 4,
                textInputAction: TextInputAction.done,
              ),

              SizedBox(height: 10.h),
            ],
          ),
        ),
      ),

      /// ✅ Button
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(4.w),
        child: Obx(
          () => GestureDetector(
            onTap: controller.isLoading.value ? null : controller.saveProject,
            child: Container(
              height: 6.h,
              decoration: BoxDecoration(
                color: controller.isLoading.value ? Colors.grey.shade400 : const Color(0xFF1B2F62),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                // ✅ Button text change
                child: controller.isLoading.value
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : Text(
                        controller.isEdit.value ? "Update Project" : "Continue",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label, {bool isRequired = false}) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        if (isRequired)
          const Text(
            ' *',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: MyColors.red33),
          ),
      ],
    );
  }

  Widget _buildTextField({
    required String hint,
    required TextEditingController controller,
    int maxLines = 1,
    String? Function(String?)? validator,
    TextInputAction? textInputAction,
    Function(String)? onFieldSubmitted,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        textInputAction: textInputAction,
        onFieldSubmitted: onFieldSubmitted,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String hint,
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    // Safety check: ensure the value is actually in the items list to prevent rendering errors
    final String? safeValue = items.contains(value) ? value : null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: (safeValue == null || safeValue.isEmpty) ? null : safeValue,
          hint: Text(hint, style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey.shade400, size: 20),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item, style: const TextStyle(fontSize: 13)),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class ProjectDetailScreen extends GetView<AddProjectController> {
  final bool isPreview;
  final ConnectorProject? previewProject;

  const ProjectDetailScreen({super.key, this.isPreview = false, this.previewProject});

  @override
  Widget build(BuildContext context) {
    // ✅ Obx ke bahar project lo
    final project = isPreview ? previewProject : controller.projectData.value;

    if (project == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Text(
              project.name,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
            if (project.id.isNotEmpty)
              Text("ID: ${project.id}", style: const TextStyle(fontSize: 11, color: MyColors.primary)),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [
            /// ✅ Network Images
            if (project.images.isNotEmpty)
              SizedBox(
                height: 18.h,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  itemCount: project.images.length,
                  itemBuilder: (context, index) {
                    final image = project.images[index];
                    return Container(
                      width: 45.w,
                      margin: EdgeInsets.only(right: 2.w),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: image.isVideo
                            ? ColoredBox(
                                color: Colors.grey.shade200,
                                child: const Icon(Icons.videocam, size: 40, color: Colors.grey),
                              )
                            : CachedNetworkImage(
                                imageUrl: image.url,
                                fit: BoxFit.cover,
                                placeholder: (context, url) =>
                                    Container(color: Colors.grey.shade200),
                                errorWidget: (context, url, error) =>
                                    Container(color: Colors.grey.shade200),
                              ),
                      ),
                    );
                  },
                ),
              ),

            // ✅ Local selected images
            if (!isPreview && project.images.isEmpty && controller.selectedImages.isNotEmpty)
              Obx(
                () => SizedBox(
                  // ✅ only this part needs Obx
                  height: 18.h,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    itemCount: controller.selectedImages.length,
                    itemBuilder: (context, index) {
                      return Container(
                        width: 45.w,
                        margin: EdgeInsets.only(right: 2.w),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(controller.selectedImages[index], fit: BoxFit.cover),
                        ),
                      );
                    },
                  ),
                ),
              ),

            SizedBox(height: 2.h),

            /// ✅ Profile + Project Name
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.grey.shade200,
                    child: Text(
                      project.name.isNotEmpty ? project.name[0].toUpperCase() : "P",
                      style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.black87),
                    ),
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project.name,
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                        ),
                        Text(
                          project.connectorProfile?.verificationDetails?.name ?? project.code,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 2.h),

            /// ✅ Details Container
            Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(8)),
                border: Border.all(color: MyColors.lightWhite),
              ),
              child: Column(
                children: [
                  _buildDetailRow(Icons.qr_code_outlined, "Project Code", project.code),
                  _buildDetailRow(Icons.location_on_outlined, "Project Area", project.area),
                  _buildDetailRow(Icons.home_outlined, "Address", project.displayAddress),
                  _buildDetailRow(
                    Icons.apartment_outlined,
                    "No. of Floors",
                    project.numberOfFloors.toString(),
                  ),
                  _buildDetailRow(Icons.category_outlined, "Project Type", project.projectType),
                  _buildDetailRow(Icons.info_outline_rounded, "Project Status", project.status),

                  if (project.approvalStatus.isNotEmpty)
                    _buildDetailRow(
                      Icons.check_circle_outline,
                      "Approval Status",
                      project.approvalStatus,
                    ),

                  if (project.description.isNotEmpty)
                    _buildDescriptionRow(
                      Icons.description_outlined,
                      "Description",
                      project.description,
                    ),

                  // if (project.comment.isNotEmpty)
                  //   _buildDescriptionRow(
                  //     Icons.note_outlined,
                  //     "Note",
                  //     project.comment,
                  //   ),
                  SizedBox(height: 2.h),

                  /// ✅ Barcode
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.2.h),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.barcode_reader, size: 16, color: Colors.grey.shade400),
                        SizedBox(width: 3.w),
                        SizedBox(
                          width: 30.w,
                          child: Text(
                            "Bar-code",
                            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                          ),
                        ),
                        Expanded(
                          child: Image.network(
                            "https://barcode.tec-it.com/barcode.ashx?data=${project.code}&code=Code128",
                            height: 60,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(height: 60, color: Colors.grey.shade200),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // SizedBox(height: 12.h),
                ],
              ),
            ),
          ],
        ),
      ),

      /// ✅ Bottom Buttons
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(4.w),
        child: isPreview
            // ✅ Preview — sirf Close
            ? InkWell(
                onTap: () => Navigator.pop(context), // ✅
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 6.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B2F62),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Text(
                      "Close",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              )
            // ✅ Add mode — Edit + Post
            : Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        controller.isEdit.value = true;
                        Get.back();
                      },
                      child: Container(
                        height: 6.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF1B2F62), width: 1.5),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.edit_outlined, color: Color(0xFF1B2F62), size: 18),
                            SizedBox(width: 2.w),
                            const Text(
                              "Edit",
                              style: TextStyle(
                                color: Color(0xFF1B2F62),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(width: 3.w),

                  // ✅ Only Post button needs Obx
                  Expanded(
                    flex: 2,
                    child: Obx(
                      () => GestureDetector(
                        onTap: controller.isLoading.value
                            ? null
                            : () => controller.postInMarketplace(),
                        child: Container(
                          height: 6.h,
                          decoration: BoxDecoration(
                            color: controller.isLoading.value
                                ? Colors.grey.shade300
                                : const Color(0xFF1B2F62),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: controller.isLoading.value
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    "Post in Marketplace",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.2.h),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade400),
          SizedBox(width: 3.w),
          SizedBox(
            width: 30.w,
            child: Text(label, style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: const BorderRadius.all(Radius.circular(2)),
              ),
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionRow(IconData icon, String label, String value) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.2.h),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade400),
          SizedBox(width: 3.w),
          SizedBox(
            width: 30.w,
            child: Text(label, style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: const BorderRadius.all(Radius.circular(2)),
              ),
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
} // ============================================================

class AddProjectController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final ConnectorHomeService _homeService = Get.find<ConnectorHomeService>();

  final projectNameController = TextEditingController();
  final projectCodeController = TextEditingController();
  final projectAreaController = TextEditingController();
  final descriptionController = TextEditingController();

  RxnString selectedFloors = RxnString();
  RxnString selectedProjectType = RxnString();
  RxnString selectedProjectStatus = RxnString();
  RxBool isLoading = false.obs;
  RxList<File> selectedImages = <File>[].obs;
  RxList<ProjectFile> existingImages = <ProjectFile>[].obs; // ✅ Add for existing images

  final List<String> floorsList = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10+'];
  final List<String> projectTypeList = ['Residential', 'Commercial', 'Industrial', 'Mixed Use'];
  final List<String> projectStatusList = ['Planning', 'In Progress', 'On Hold', 'Completed'];

  RxList<Address> userAddresses = <Address>[].obs;
  Rx<Address?> selectedAddress = Rx<Address?>(null);
  RxList<ConnectorProject> projects = <ConnectorProject>[].obs;

  RxBool isEdit = false.obs;
  Rxn<ConnectorProject> editProject = Rxn<ConnectorProject>();
  Rxn<ConnectorProject> projectData = Rxn<ConnectorProject>(); // ✅ ConnectorProject

  // ✅ Edit mode me data load karo
  void loadProjectData(ConnectorProject project) {
    isEdit.value = true;
    editProject.value = project;
    projectNameController.text = project.name;
    existingImages.assignAll(project.images); // ✅ Populate existing images
    projectCodeController.text = project.code;
    projectAreaController.text = project.area;
    final int floors = project.numberOfFloors;
    selectedFloors.value = floors >= 10 ? '10+' : floors.toString();

    selectedProjectType.value = projectTypeList.contains(project.projectType)
        ? project.projectType
        : (project.projectType.isNotEmpty ? project.projectType : null);

    selectedProjectStatus.value = projectStatusList.contains(project.status)
        ? project.status
        : (project.status.isNotEmpty ? project.status : "Planning");

    descriptionController.text = project.description;

    // ✅ Address auto select
    if (userAddresses.isNotEmpty) {
      final matched = userAddresses.firstWhereOrNull((a) => a.id.toString() == project.addressId);
      selectedAddress.value = matched ?? userAddresses.first;
    }
  }

  // ✅ Reset form
  void resetForm() {
    isEdit.value = false;
    editProject.value = null;
    projectData.value = null;
    projectNameController.clear();
    projectCodeController.clear();
    projectAreaController.clear();
    descriptionController.clear();
    selectedFloors.value = null;
    selectedProjectType.value = null;
    selectedProjectStatus.value = null;
    selectedImages.clear();
    existingImages.clear(); // ✅ Clear existing
    selectedAddress.value = userAddresses.isNotEmpty
        ? (userAddresses.firstWhereOrNull((e) => e.isDefault == true) ?? userAddresses.first)
        : null;
  }

  Future<void> toggleProjectActiveStatus(ConnectorProject project, bool isActive) async {
    try {
      // ✅ Pehle local update karo — UI turant change hoga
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
          isActive: isActive, // ✅ new value
          createdAt: project.createdAt,
          updatedAt: project.updatedAt,
        );
        projects.refresh(); // ✅ UI update
      }

      final fields = {"isActive": isActive.toString()};
      await _homeService.updateProject(projectId: project.id, fields: fields);
    } catch (e) {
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
          isActive: !isActive, // ✅ revert
          createdAt: project.createdAt,
          updatedAt: project.updatedAt,
        );
        projects.refresh();
      }
      SnackBars.errorSnackBar(content: "Failed to update project status");
    }
  }

  // ✅ Save or Update
  Future<void> saveProject() async {
    if (!formKey.currentState!.validate()) return;
    if (selectedAddress.value == null) {
      SnackBars.errorSnackBar(content: "Please select an address");
      return;
    }
    if (selectedFloors.value == null || selectedFloors.value!.isEmpty) {
      SnackBars.errorSnackBar(content: "Please select number of floors");
      return;
    }
    if (selectedProjectType.value == null || selectedProjectType.value!.isEmpty) {
      SnackBars.errorSnackBar(content: "Please select project type");
      return;
    }

    try {
      isLoading.value = true;

      if (isEdit.value) {
        await updateProject();
      } else {
        // ✅ ConnectorProject set karo preview ke liye
        projectData.value = ConnectorProject(
          id: '',
          connectorProfileId: '',
          name: projectNameController.text.trim(),
          code: projectCodeController.text.trim(),
          area: projectAreaController.text.trim(),
          addressId: selectedAddress.value?.id ?? '',
          address: selectedAddress.value == null
              ? null
              : ConnectorProjectAddress.fromAddress(selectedAddress.value!),
          numberOfFloors: int.tryParse(selectedFloors.value ?? "") ?? 0,
          projectType: selectedProjectType.value ?? "",
          status: selectedProjectStatus.value == null || selectedProjectStatus.value!.isEmpty
              ? "Planning"
              : selectedProjectStatus.value!,
          description: descriptionController.text.trim(),
          comment: '',
          approvalStatus: '',
          images: [], // ✅ local files alag handle
          isActive: true,
          createdAt: '',
          updatedAt: '',
        );
        Get.to(() => const ProjectDetailScreen());
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: "Something went wrong");
      Get.printError(info: 'saveProject error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ✅ Update API
  Future<void> updateProject() async {
    try {
      final Map<String, dynamic> fields = {
        "name": projectNameController.text.trim(),
        "area": projectAreaController.text.trim(),
        "addressId": selectedAddress.value?.id ?? "",
        "numberOfFloors": selectedFloors.value,
        "projectType": selectedProjectType.value,
        "status": selectedProjectStatus.value == null || selectedProjectStatus.value!.isEmpty
            ? "Planning"
            : selectedProjectStatus.value!,
        "description": descriptionController.text.trim(),
      };

      final List<MapEntry<String, String>> files = [];
      for (final image in selectedImages) {
        files.add(MapEntry("files", image.path));
      }

      final response = await _homeService.updateProject(
        projectId: editProject.value?.id ?? "",
        fields: fields,
        files: files,
      );

      if (response != null && (response['success'] == true || response['data'] != null)) {
        // ✅ Force a full refresh from server to pick up new image URLs and other changes
        await fetchProjects(forceRefresh: true, showLoading: false);

        // Final UI signal
        projects.refresh();
      }

      SnackBars.successSnackBar(content: "Project updated successfully!");
      resetForm();
      Get.to(() => const ProjectSuccessScreen(isUpdate: true));
    } catch (e) {
      SnackBars.errorSnackBar(content: "Failed to update project");
      Get.printError(info: 'updateProject error: $e');
    }
  }

  // ✅ Post in Marketplace
  Future<void> postInMarketplace() async {
    try {
      isLoading.value = true;
      final Map<String, dynamic> fields = {
        "name": projectNameController.text.trim(),
        "area": projectAreaController.text.trim(),
        "addressId": selectedAddress.value?.id ?? "",
        "numberOfFloors": selectedFloors.value == null || selectedFloors.value!.isEmpty
            ? "0"
            : selectedFloors.value!,
        "projectType": selectedProjectType.value == null || selectedProjectType.value!.isEmpty
            ? ""
            : selectedProjectType.value!,
        "status": selectedProjectStatus.value == null || selectedProjectStatus.value!.isEmpty
            ? "Planning"
            : selectedProjectStatus.value!,
        "description": descriptionController.text.trim(),
      };

      final List<MapEntry<String, String>> files = [];
      for (final image in selectedImages) {
        files.add(MapEntry("files", image.path));
      }

      final response = await _homeService.createProject(fields: fields, files: files);

      if (response != null && (response['success'] == true || response['data'] != null)) {
        // ✅ Force a full refresh from server to pick up new project with image URLs
        await fetchProjects(forceRefresh: true, showLoading: false);

        // Final UI signal
        projects.refresh();
      }

      SnackBars.successSnackBar(content: "Project created successfully!");
      resetForm();
      Get.to(() => const ProjectSuccessScreen());
    } catch (e) {
      SnackBars.errorSnackBar(content: "Failed to post project");
      Get.printError(info: 'postInMarketplace error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteProject(String projectId) async {
    isLoading.value = true;
    try {
      await _homeService.deleteProject(projectId);
      projects.removeWhere((p) => p.id == projectId);

      // ✅ Sync with EditProductController if it's currently active in memory
      if (Get.isRegistered<EditProductController>()) {
        try {
          final other = Get.find<EditProductController>();
          other.projects.removeWhere((p) => p.id == projectId);
          other.projects.refresh();
        } catch (e) {
          log("AddProjectController: Failed to sync with EditProductController: $e");
        }
      }

      // ✅ Sync with local cache
      final jsonList = projects.map((e) => e.toJson()).toList();
      myPref.setProjects(jsonList);

      projects.refresh();

      SnackBars.successSnackBar(content: "Project deleted successfully");
    } catch (e) {
      SnackBars.errorSnackBar(content: "Failed to delete project: $e");
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onInit() {
    super.onInit();
    if (myPref.getToken().isNotEmpty && myPref.role.val == "connector") {
      initialFetch();
    }
  }

  Future<void> initialFetch() async {
    isLoading.value = true;
    try {
      await Future.wait([fetchAddresses(showLoading: false), fetchProjects(showLoading: false)]);
    } catch (e) {
      log("Initial fetch error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchAddresses({bool showLoading = true}) async {
    if (showLoading) isLoading.value = true;
    try {
      final response = await _homeService.getAddress();
      userAddresses.assignAll(response.data?.addresses ?? []);
      if (userAddresses.isNotEmpty && selectedAddress.value == null) {
        selectedAddress.value =
            userAddresses.firstWhereOrNull((e) => e.isDefault == true) ?? userAddresses.first;
      }
    } catch (e) {
      log("Error fetching addresses: $e");
    } finally {
      if (showLoading) isLoading.value = false;
    }
  }

  Future<void> fetchProjects({bool showLoading = true, bool forceRefresh = false}) async {
    if (showLoading) isLoading.value = true;

    try {
      // ✅ STEP 1: Check cache (skip if forceRefresh is true)
      if (!forceRefresh) {
        final data = myPref.getProjects();

        if (data != null) {
          log("📦 Getting from cache");
          final cachedList = data.map((e) => ConnectorProject.fromJson(e)).toList();
          projects.assignAll(cachedList);
          return;
        }
      }

      // ❌ STEP 2: Call API
      log("🌐 Calling getProjects API");

      final response = await _homeService.getProjects();

      projects.assignAll(response.data);

      // ✅ STEP 3: Save to cache
      final jsonList = response.data.map((e) => e.toJson()).toList();

      myPref.setProjects(jsonList);

      log("💾 Projects saved to cache");
    } catch (e) {
      log("❌ Error fetching projects: $e");

      SnackBars.errorSnackBar(content: "Failed to fetch projects. Please try again.");
    } finally {
      if (showLoading) isLoading.value = false;
    }
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final List<XFile> images = await picker.pickMultiImage();
    if (images.isNotEmpty) {
      selectedImages.addAll(images.map((e) => File(e.path)));
    }
  }

  @override
  void onClose() {
    // Note: Explicitly disposing TextEditingControllers can cause issues if
    // GetX reuses the controller instance (e.g., when navigating back and forth).
    // Let the controller's own lifecycle manage general clean-up.
    super.onClose();
  }
}

class ProjectModel {
  String? name;
  String? code;
  String? area;
  String? address;
  String? numberOfFloors;
  String? projectType;
  String? status;
  String? description;
  String? comment;
  String? id;
  List<File> images;

  ProjectModel({
    this.name,
    this.code,
    this.area,
    this.address,
    this.numberOfFloors,
    this.projectType,
    this.status,
    this.description,
    this.comment,
    this.id,
    this.images = const [],
  });
}

// ✅ Success Screen
class ProjectSuccessScreen extends StatefulWidget {
  final bool isUpdate; // ✅ add karo
  const ProjectSuccessScreen({super.key, this.isUpdate = false});

  @override
  State<ProjectSuccessScreen> createState() => _ProjectSuccessScreenState();
}

class _ProjectSuccessScreenState extends State<ProjectSuccessScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _scaleAnimation = CurvedAnimation(parent: _animationController, curve: Curves.elasticOut);

    _fadeAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeIn);

    _animationController.forward();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        // Get.offAllNamed(Routes.CONNECTOR_PROJECTS);
        Get.until((route) => route.settings.name == Routes.CONNECTOR_PROJECTS);
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              /// ✅ Outer Ring
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(color: Colors.green.shade50, shape: BoxShape.circle),
                child: Center(
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.check_rounded, color: Colors.green.shade600, size: 60),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              /// ✅ Title — create/update
              Text(
                widget.isUpdate ? "Project Updated" : "Project Created", // ✅
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 8),

              Text(
                "Successfully!",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.green.shade500,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              Text(
                widget.isUpdate
                    ? "Your project has been\nupdated successfully." // ✅
                    : "Your project has been\nposted in the marketplace.",
                style: TextStyle(fontSize: 14, color: Colors.grey.shade500, height: 1.6),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 48),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 60),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        backgroundColor: Colors.grey.shade200,
                        color: Colors.green.shade400,
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Redirecting to projects...",
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
