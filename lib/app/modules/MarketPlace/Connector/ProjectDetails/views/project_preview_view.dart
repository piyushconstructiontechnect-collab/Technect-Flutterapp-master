import 'dart:io';

import 'package:construction_technect/app/core/utils/common_appbar.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ProjectDetails/controllers/edit_product_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ProjectDetails/models/connector_Project_model.dart';

class ProjectPreviewView extends StatelessWidget {
  const ProjectPreviewView({super.key});

  @override
  Widget build(BuildContext context) {
    final ConnectorProject project = Get.arguments as ConnectorProject;
    final bool isPreview = project.id.isEmpty;
    final EditProductController controller = Get.find<EditProductController>();

    return LoaderWrapper(
      isLoading: controller.isLoading,
      child: Scaffold(
        backgroundColor: MyColors.white,
        appBar: CommonAppBar(
          title: Text(isPreview ? "Project Preview" : project.name),
          isCenter: false,
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Section
              if (isPreview)
                Obx(() {
                  final totalImages = project.images.length + controller.images.length;
                  return totalImages > 0
                      ? SizedBox(
                          height: 250,
                          child: PageView.builder(
                            itemCount: totalImages,
                            itemBuilder: (context, index) {
                              if (index < project.images.length) {
                                return CachedNetworkImage(
                                  imageUrl: project.images[index].url,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(
                                    color: Colors.grey[200],
                                    child: const Center(child: CircularProgressIndicator()),
                                  ),
                                  errorWidget: (context, url, error) => Container(
                                    color: Colors.grey[200],
                                    child: const Icon(Icons.broken_image, size: 50),
                                  ),
                                );
                              } else {
                                final localIndex = index - project.images.length;
                                return Image.file(
                                  File(controller.images[localIndex].path!),
                                  fit: BoxFit.cover,
                                );
                              }
                            },
                          ),
                        )
                      : _buildEmptyImage();
                })
              else
                project.images.isNotEmpty
                    ? SizedBox(
                        height: 250,
                        child: PageView.builder(
                          itemCount: project.images.length,
                          itemBuilder: (context, index) {
                            return CachedNetworkImage(
                              imageUrl: project.images[index].url,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: Colors.grey[200],
                                child: const Center(child: CircularProgressIndicator()),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: Colors.grey[200],
                                child: const Icon(Icons.broken_image, size: 50),
                              ),
                            );
                          },
                        ),
                      )
                    : _buildEmptyImage(),

              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            project.name,
                            style: MyTexts.bold20.copyWith(color: MyColors.primary),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: _getStatusColor(project.status).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            project.status,
                            style: MyTexts.medium12.copyWith(
                              color: _getStatusColor(project.status),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Gap(8),
                    Text(
                      "${project.projectType} Project",
                      style: MyTexts.medium16.copyWith(color: Colors.grey[700]),
                    ),
                    const Gap(16),
                    const Divider(),
                    const Gap(16),
                    _buildInfoRow(Icons.straighten, "Area", project.area),
                    const Gap(12),
                    _buildInfoRow(Icons.layers, "Floors", "${project.numberOfFloors} Floors"),
                    const Gap(12),
                    _buildInfoRow(Icons.location_on, "Address", project.displayAddress),
                    const Gap(24),
                    Text("Description", style: MyTexts.bold16.copyWith(color: MyColors.primary)),
                    const Gap(8),
                    Text(
                      project.description,
                      style: MyTexts.regular14.copyWith(color: Colors.black87, height: 1.5),
                    ),
                    const Gap(32),
                    RoundedButton(
                      buttonName: controller.editingProjectId != null
                          ? "Update Project"
                          : "Create Project",
                      onTap: () => controller.submitProject(),
                    ),
                    const Gap(16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyImage() {
    return Container(
      height: 200,
      width: double.infinity,
      color: Colors.grey[200],
      child: const Icon(Icons.image, size: 100, color: Colors.grey),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: MyColors.primary),
        const Gap(12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: MyTexts.regular12.copyWith(color: Colors.grey[600])),
            Text(value, style: MyTexts.medium14.copyWith(color: Colors.black)),
          ],
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'in progress':
        return Colors.orange;
      case 'planning':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}
