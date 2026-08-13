import 'package:construction_technect/app/core/utils/common_appbar.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/views/add_project_details.dert.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ProjectDetails/models/connector_Project_model.dart';

class ManageProjectsView extends StatefulWidget {
  const ManageProjectsView({super.key});

  @override
  State<ManageProjectsView> createState() => _ManageProjectsViewState();
}

class _ManageProjectsViewState extends State<ManageProjectsView> {
  final AddProjectController controller = Get.put(AddProjectController());
  @override
  void initState() {
    super.initState();
    // Ensure data is refreshed whenever we come to this screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.initialFetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.white,
      appBar: CommonAppBar(
        title: const Text('Manage Projects'),
        isCenter: false,
        leading: GestureDetector(
          onTap: () {
            Navigator.pop(context);
            // Get.back();
          },
          child: const Icon(Icons.arrow_back),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (Get.find<CommonController>().checkGuestAndRedirect(context)) return;
          controller.resetForm();
          Get.lazyPut(() => AddProjectController());
          Get.to(const AddProjectScreen());
          // Get.toNamed(Routes.CONNECTOR_ADD_PROJECT);
        },
        backgroundColor: MyColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Gap(8),
                Text("Projects", style: MyTexts.medium16.copyWith(color: MyColors.primary)),
                Container(
                  height: 3,
                  width: 60,
                  margin: const EdgeInsets.only(top: 4),
                  decoration: const BoxDecoration(
                    color: MyColors.primary,
                    borderRadius: BorderRadius.all(Radius.circular(2)),
                  ),
                ),
                const Gap(16),
              ],
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.projects.isEmpty) {
                return RefreshIndicator(
                  onRefresh: () => controller.fetchProjects(),
                  child: ListView(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: MediaQuery.of(context).size.height * 0.2),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.folder_open, size: 64, color: Colors.grey),
                              const Gap(16),
                              Text(
                                "No projects found",
                                style: MyTexts.medium16.copyWith(color: Colors.grey),
                              ),
                              const Gap(24),
                              ElevatedButton(
                                onPressed: () {
                                  if (Get.find<CommonController>().checkGuestAndRedirect(context)) return;
                                  controller.resetForm();
                                  Get.to(() => const AddProjectScreen());
                                  // if (Get.find<CommonController>().checkGuestAndRedirect()) return;
                                  // controller.resetForm();
                                  // Get.to(EditProjectView());
                                  // Get.toNamed(Routes.CONNECTOR_ADD_PROJECT);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: MyColors.primary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text(
                                  "Create New Project",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => controller.fetchProjects(),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: controller.projects.length,
                  itemBuilder: (context, index) {
                    final project = controller.projects[index];
                    return _buildProjectCard(project, controller);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectCard(ConnectorProject project, AddProjectController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ Circular Image — same as inventory card
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(shape: BoxShape.circle),
            child: ClipOval(
              child: project.images.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: project.images.first.url,
                      fit: BoxFit.cover,
                      errorWidget: (_, _, _) => ColoredBox(
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.image, color: Colors.grey, size: 24),
                      ),
                    )
                  : ColoredBox(
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.image, color: Colors.grey, size: 24),
                    ),
            ),
          ),
          const SizedBox(width: 12),

          // ✅ Details Section
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        project.name,
                        style: MyTexts.bold13.copyWith(
                          color: Colors.black,
                          fontWeight: FontWeight.w400,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (project.approvalStatus.toLowerCase() == 'approved')
                      const Icon(Icons.check_circle, color: Colors.green, size: 16),
                    const Spacer(),

                    // ✅ View
                    GestureDetector(
                      onTap: () => Get.to(
                        () => ProjectDetailScreen(isPreview: true, previewProject: project),
                      ),
                      child: Icon(Icons.visibility_outlined, color: Colors.grey.shade600, size: 20),
                    ),

                    const SizedBox(width: 12),

                    // ✅ Edit
                    GestureDetector(
                      onTap: () {
                        controller.loadProjectData(project);
                        Get.to(() => const AddProjectScreen());
                      },
                      child: Icon(Icons.edit_outlined, color: Colors.grey.shade600, size: 20),
                    ),
                    const SizedBox(width: 12),

                    // ✅ Delete
                    GestureDetector(
                      onTap: () => _confirmDelete(project, controller),
                      child: Icon(Icons.delete_outline, color: Colors.grey.shade600, size: 20),
                    ),
                  ],
                ),

                // ✅ Project Code
                Text(
                  project.code.isNotEmpty ? project.code : "CTP - #${project.id.substring(0, 4)}",
                  style: MyTexts.medium12.copyWith(color: MyColors.primary),
                ),

                // ✅ Area + Status + Switch — same as inventory price/qty row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "Area  ",
                                style: MyTexts.regular13.copyWith(color: Colors.grey),
                              ),
                              TextSpan(
                                text: project.area,
                                style: MyTexts.medium12.copyWith(color: Colors.black87),
                              ),
                            ],
                          ),
                        ),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "   |   Floors  ",
                                style: MyTexts.regular12.copyWith(color: Colors.grey),
                              ),
                              TextSpan(
                                text: project.numberOfFloors.toString(),
                                style: MyTexts.medium12.copyWith(color: Colors.black87),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    // Row(
                    //   children: [
                    //     Text(project.status, style: MyTexts.medium13.copyWith(color: Colors.black)),
                    //     const Gap(5),
                    //     Obx(() {
                    //       final updatedProject =
                    //           controller.projects.firstWhereOrNull((p) => p.id == project.id) ??
                    //           project;

                    //       return SizedBox(
                    //         height: 24,
                    //         width: 40,
                    //         child: Switch(
                    //           value: updatedProject.isActive,
                    //           onChanged: (val) {
                    //             // ✅ updatedProject pass karo — project nahi
                    //             controller.toggleProjectActiveStatus(updatedProject, val);
                    //           },
                    //           activeColor: Colors.white,
                    //           activeTrackColor: const Color(0xFFFFE082),
                    //           inactiveThumbColor: Colors.white,
                    //           inactiveTrackColor: Colors.grey.shade300,
                    //         ),
                    //       );
                    //     }),
                    //   ],
                    // ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
    ConnectorProject project,
    AddProjectController controller, // ✅ AddProjectController use karo
  ) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          "Delete Project",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black87),
        ),
        content: Text(
          'Are you sure you want to delete "${project.name}"? This action cannot be undone.',
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600, height: 1.5),
        ),
        actions: [
          // ✅ Cancel
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Cancel",
              style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w500),
            ),
          ),
          // ✅ Delete
          ElevatedButton(
            onPressed: () {
              Get.back();
              Navigator.pop(context);
              controller.deleteProject(project.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // void _confirmDelete(
  //   ConnectorProject project,
  //   EditProductController controller,
  // ) {
  //   Get.dialog(
  //     AlertDialog(
  //       title: const Text("Delete Project"),
  //       content: const Text("Are you sure you want to delete this project?"),
  //       actions: [
  //         TextButton(onPressed: () => Get.back(), child: const Text("Cancel")),
  //         ElevatedButton(
  //           onPressed: () {
  //             Get.back();
  //             controller.deleteProject(project.id);
  //           },
  //           style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
  //           child: const Text("Delete", style: TextStyle(color: Colors.white)),
  //         ),
  //       ],
  //     ),
  //   );
  // }
}
