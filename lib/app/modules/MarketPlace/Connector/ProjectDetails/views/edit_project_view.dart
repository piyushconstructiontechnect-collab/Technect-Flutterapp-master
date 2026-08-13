import 'dart:io';

import 'package:construction_technect/app/core/utils/common_appbar.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/widgets/common_dropdown.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ProjectDetails/controllers/edit_product_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ProjectDetails/models/connector_Project_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/AddressModel.dart';
import 'package:file_picker/file_picker.dart';

class EditProjectView extends StatelessWidget {
  const EditProjectView({super.key});

  @override
  Widget build(BuildContext context) {
    final EditProductController controller = Get.find<EditProductController>();

    // Safety check: if view is built but data is empty, trigger fetch
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.userAddresses.isEmpty && !controller.isLoading.value) {
        controller.initialFetch();
      }
    });

    return LoaderWrapper(
      isLoading: controller.isLoading,
      child: GestureDetector(
        onTap: () => hideKeyboard(),
        child: Scaffold(
          backgroundColor: MyColors.white,
          appBar: CommonAppBar(
            title: Text(controller.editingProjectId != null ? 'Edit Project' : 'Add Project'),
            isCenter: false,
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: controller.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Project Images", style: MyTexts.medium14.copyWith(color: MyColors.black)),
                    const Gap(8),
                    Obx(
                      () => SizedBox(
                        height: 100,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            ...controller.existingImages.asMap().entries.map((entry) {
                              final int index = entry.key;
                              final ProjectFile file = entry.value;
                              return Stack(
                                children: [
                                  Container(
                                    width: 90,
                                    height: 90,
                                    margin: const EdgeInsets.only(right: 12, top: 5, bottom: 5),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.grey[300]!),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: getImageView(
                                        finalUrl: file.url,
                                        fit: BoxFit.cover,
                                        height: 90,
                                        width: 90,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 0,
                                    right: 7,
                                    child: GestureDetector(
                                      onTap: () => controller.removeExistingImage(index),
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }),
                            ...controller.images.asMap().entries.map((entry) {
                              final int index = entry.key;
                              final PlatformFile file = entry.value;
                              return Stack(
                                children: [
                                  Container(
                                    width: 90,
                                    height: 90,
                                    margin: const EdgeInsets.only(right: 12, top: 5, bottom: 5),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.grey[300]!),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.file(File(file.path!), fit: BoxFit.cover),
                                    ),
                                  ),
                                  Positioned(
                                    top: 0,
                                    right: 7,
                                    child: GestureDetector(
                                      onTap: () => controller.removeImage(index),
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }),

                            if (controller.images.length < 10)
                              GestureDetector(
                                onTap: () => _showMediaPicker(context, controller),
                                child: Container(
                                  width: 90,
                                  height: 90,
                                  margin: const EdgeInsets.only(top: 5, bottom: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.grey[300]!),
                                  ),
                                  child: const Icon(Icons.add_a_photo, color: Colors.grey),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const Gap(16),
                    CommonTextField(
                      hintText: "Enter project name",
                      headerText: "Project Name",
                      isRed: true,
                      controller: controller.pNameController,
                      validator: (value) => validateName(value, fieldName: "Project Name"),
                    ),
                    const Gap(16),
                    CommonTextField(
                      isRed: true,
                      hintText: "Enter project area (e.g. 25,000 sq.ft)",
                      headerText: "Project Area",
                      controller: controller.pAreaController,
                      validator: (value) => validateDescription(value, fieldName: "Project Area"),
                    ),
                    const Gap(16),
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
                      items: controller.userAddresses,
                      selectedValue: controller.selectedAddress,
                      onChanged: (address) {
                        if (kDebugMode) {
                          print("Address Selected: ${address?.id}");
                        }
                      },
                      itemLabel: (address) => "${address.addressLine1}, ${address.city}",
                    ),
                    const Gap(16),
                    Row(
                      children: [
                        Expanded(
                          child: CommonDropdown<String>(
                            hintText: "Select Floors",
                            headerText: "No. of Floors",
                            items: controller.floorOptions,
                            selectedValue: controller.selectedFloors,
                            itemLabel: (item) => item,
                          ),
                        ),
                        const Gap(16),
                        Expanded(
                          child: CommonDropdown<String>(
                            hintText: "Select Type",
                            headerText: "Project Type",
                            items: controller.projectTypeOptions,
                            selectedValue: controller.selectedProjectType,
                            itemLabel: (item) => item,
                          ),
                        ),
                      ],
                    ),
                    const Gap(16),
                    CommonDropdown<String>(
                      hintText: "Select Status",
                      headerText: "Project Status",
                      items: controller.statusOptions,
                      selectedValue: controller.selectedValue,
                      itemLabel: (item) => item,
                    ),
                    const Gap(16),
                    CommonTextField(
                      hintText: "Enter project description",
                      headerText: "Description",
                      isRed: true,
                      controller: controller.pDescController,
                      maxLine: 5,
                      validator: (value) => validateDescription(value, fieldName: "Description"),
                    ),
                    const Gap(24),
                    RoundedButton(
                      buttonName: "Continue",
                      onTap: () {
                        if (!controller.formKey.currentState!.validate()) {
                          return;
                        }
                        if (controller.selectedAddress.value == null) {
                          SnackBars.errorSnackBar(content: "Please select an address");
                          return;
                        }
                        if (controller.selectedFloors.value?.isEmpty ?? true) {
                          SnackBars.errorSnackBar(content: "Please select number of floors");
                          return;
                        }
                        if (controller.selectedProjectType.value?.isEmpty ?? true) {
                          SnackBars.errorSnackBar(content: "Please select project type");
                          return;
                        }

                        // Create a temporary ConnectorProject object for preview
                        final previewProject = ConnectorProject(
                          id: controller.editingProjectId ?? "",
                          connectorProfileId: "",
                          name: controller.pNameController.text.trim(),
                          code: "",
                          area: controller.pAreaController.text.trim(),
                          addressId: controller.selectedAddress.value?.id?.toString() ?? "",
                          address: controller.selectedAddress.value == null
                              ? null
                              : ConnectorProjectAddress.fromAddress(
                                  controller.selectedAddress.value!,
                                ),
                          numberOfFloors: int.tryParse(controller.selectedFloors.value ?? "0") ?? 0,
                          projectType: controller.selectedProjectType.value ?? "",
                          status: controller.selectedValue.value ?? "",
                          description: controller.pDescController.text.trim(),
                          comment: "",
                          approvalStatus: "Review",
                          images: controller.existingImages.toList(),
                          isActive: true,
                          createdAt: "",
                          updatedAt: "",
                        );

                        Get.toNamed(Routes.CONNECTOR_PROJECT_PREVIEW, arguments: previewProject);
                      },
                    ),
                    const Gap(16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showMediaPicker(BuildContext context, EditProductController controller) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Add Media", style: MyTexts.bold18),
            const Gap(20),
            ListTile(
              leading: const Icon(Icons.photo_library, color: MyColors.primary),
              title: const Text("Photo Gallery"),
              onTap: () {
                Get.back();
                controller.pickImages();
              },
            ),
            ListTile(
              leading: const Icon(Icons.videocam, color: MyColors.primary),
              title: const Text("Video"),
              onTap: () {
                Get.back();
                controller.pickVideo();
              },
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: MyColors.primary),
              title: const Text("Document (PDF)"),
              onTap: () {
                Get.back();
                controller.pickPDF();
              },
            ),
            const Gap(10),
          ],
        ),
      ),
    );
  }
}
