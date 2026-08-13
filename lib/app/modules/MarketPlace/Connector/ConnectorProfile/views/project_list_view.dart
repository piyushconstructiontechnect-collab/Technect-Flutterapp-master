import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/views/add_project_details.dert.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ProjectDetails/controllers/edit_product_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ProjectDetails/models/connector_Project_model.dart';

class ProjectListView extends StatefulWidget {
  const ProjectListView({super.key});

  @override
  State<ProjectListView> createState() => _ProjectListViewState();
}

class _ProjectListViewState extends State<ProjectListView> {
  final EditProductController controller = Get.find<EditProductController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.initialFetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(
          child: Padding(padding: EdgeInsets.all(12.0), child: CircularProgressIndicator()),
        );
      }

      if (controller.projects.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                const Text("No projects found"),
                // Add Project Button
                ElevatedButton(
                  style: ButtonStyle(
                    backgroundColor: const MaterialStatePropertyAll(MyColors.primary),
                    foregroundColor: MaterialStatePropertyAll(MyColors.white),
                    shape: MaterialStatePropertyAll(
                      RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                  onPressed: () {
                    if (Get.find<CommonController>().checkGuestAndRedirect(context)) return;
                    controller.resetForm();
                    Get.lazyPut(() => AddProjectController());
                    Get.to(const AddProjectScreen());
                    // if (Get.find<CommonController>().checkGuestAndRedirect()) return;
                    // Get.toNamed(Routes.CONNECTOR_ADD_PROJECT);
                  },
                  child: const Text("Add Project"),
                ),
              ],
            ),
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Text("Project Details", style: MyTexts.medium16),
          ),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: controller.projects.length,
            itemBuilder: (context, index) {
              final project = controller.projects[index];
              return _buildProjectCard(project, controller, index + 1);
            },
          ),
        ],
      );
    });
  }

  Widget _buildProjectCard(ConnectorProject project, EditProductController controller, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: MyColors.lightWhite, width: 0.5),
        borderRadius: const BorderRadius.all(Radius.circular(8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text("$index.", style: MyTexts.medium16.copyWith(color: MyColors.primary)),
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (project.images.isNotEmpty)
                      SizedBox(
                        height: 180,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: project.images.length,
                          itemBuilder: (context, idx) {
                            return Container(
                              width: 250,
                              margin: const EdgeInsets.only(right: 12),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: CachedNetworkImage(
                                  imageUrl: project.images[idx].url,
                                  fit: BoxFit.cover,
                                  errorWidget: (context, url, error) => Container(
                                    color: Colors.grey[200],
                                    child: const Icon(Icons.broken_image),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    const Gap(16),
                    _buildDetailRow(Icons.account_balance_outlined, "Project Name", project.name),
                    _buildDetailRow(
                      Icons.tag,
                      "Project Code",
                      project.code.isNotEmpty ? project.code : "N/A",
                    ),
                    _buildDetailRow(Icons.crop_free, "Area", "${project.area} sqft"),
                    _buildDetailRow(Icons.assignment_outlined, "Project Type", project.projectType),
                    _buildDetailRow(
                      Icons.layers_outlined,
                      "No. of Floors",
                      project.numberOfFloors.toString(),
                    ),
                    _buildDetailRow(Icons.info_outline, "Project Status", project.status),
                    _buildDetailRow(
                      Icons.location_on_outlined,
                      "Project Address",
                      project.displayAddress,
                    ),
                    _buildDetailRow(
                      Icons.description_outlined,
                      "Project Description",
                      project.description,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Gap(12),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.end,
          //   children: [
          //     Text("Active Status", style: MyTexts.regular14),
          //     const Gap(8),
          //     SizedBox(
          //       height: 30,
          //       child: Switch(
          //         value: project.isActive,
          //         onChanged: (val) {
          //           controller.toggleProjectActiveStatus(project, val);
          //         },
          //         activeColor: Colors.white,
          //         activeTrackColor: Colors.green,
          //         inactiveThumbColor: Colors.white,
          //         inactiveTrackColor: Colors.grey.shade300,
          //       ),
          //     ),
          //     const Gap(16),
          //     GestureDetector(
          //       onTap: () => _confirmDelete(project, controller),
          //       child: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
          //     ),
          //   ],
          // ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(label, style: MyTexts.regular15.copyWith(color: Colors.grey.shade600)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(value, style: MyTexts.medium14.copyWith(color: Colors.black87)),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(ConnectorProject project, EditProductController controller) {
    Get.dialog(
      AlertDialog(
        title: const Text("Delete Project"),
        content: const Text("Are you sure you want to delete this project?"),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.deleteProject(project.id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
