import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ProjectDetails/models/connector_Project_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Projects/controllers/project_detail_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Projects/views/projects_view.dart';

class ProjectDetailView extends GetView<ProjectDetailController> {
  const ProjectDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final project = controller.project.value;
        if (project == null) {
          return const Center(child: Text("Project not found"));
        }
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImageGallery(project),
              _buildProfileHeader(project),
              _buildProjectDetails(project),
              const SizedBox(height: 10),
              _buildConnectButton(context),
              const SizedBox(height: 100), // Space for bottom nav
            ],
          ),
        );
      }),
      bottomNavigationBar: const ProjectsBottomNavBar(),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: InkWell(
          onTap: () => Navigator.pop(context),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4)],
            ),
            child: const Icon(Icons.arrow_back, color: Colors.black, size: 20),
          ),
        ),
      ),
      title: Obx(() {
        final project = controller.project.value;
        return Column(
          children: [
            Text(
              project?.name ?? "Project Name",
              style: MyTexts.medium18.copyWith(color: Colors.black, fontWeight: FontWeight.bold),
            ),
            if (project != null)
              Text(
                "Project ID - #${project.code}",
                style: MyTexts.regular12.copyWith(
                  color: const Color(0xFF1B2F62).withValues(alpha: 0.6),
                ),
              ),
          ],
        );
      }),
      centerTitle: true,
      // actions: [
      //   Padding(
      //     padding: const EdgeInsets.all(8.0),
      //     child: Container(
      //       decoration: BoxDecoration(
      //         color: Colors.white,
      //         shape: BoxShape.circle,
      //         border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
      //         boxShadow: [
      //           BoxShadow(
      //             color: Colors.black.withValues(alpha: 0.05),
      //             blurRadius: 4,
      //           ),
      //         ],
      //       ),
      //       child: IconButton(
      //         icon: const Icon(Icons.more_vert, color: Colors.black, size: 20),
      //         onPressed: () {},
      //       ),
      //     ),
      //   ),
      // ],
    );
  }

  Widget _buildImageGallery(ConnectorProject project) {
    final List<ProjectFile> images = project.images;

    if (images.isEmpty) {
      return Container(
        height: 200,
        width: double.infinity,
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          image: const DecorationImage(image: AssetImage(Asset.explore), fit: BoxFit.cover),
        ),
      );
    }

    return Container(
      height: 220,
      margin: const EdgeInsets.only(top: 8, bottom: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: images.length,
        itemBuilder: (context, index) {
          return Container(
            width: 200,
            margin: const EdgeInsets.only(right: 12),
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              child: CachedNetworkImage(
                imageUrl: images[index].url,
                fit: BoxFit.cover,
                placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                errorWidget: (context, url, error) => Image.asset(Asset.explore, fit: BoxFit.cover),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileHeader(ConnectorProject project) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // CircleAvatar(
          //   radius: 30,
          //   backgroundColor: Colors.grey.shade100,
          //   backgroundImage: const AssetImage(Asset.profil),
          // ),
          // const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.name,
                    style: MyTexts.regular12.copyWith(color: Colors.grey.shade500),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    project.connectorProfile?.displayName ?? "Name",
                    style: MyTexts.medium16.copyWith(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    project.connectorProfile?.verificationDetails?.address ??
                        "Address not available",
                    style: MyTexts.medium12.copyWith(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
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

  Widget _buildProjectDetails(ConnectorProject project) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.01), blurRadius: 20, spreadRadius: 5),
        ],
      ),
      child: Column(
        children: [
          _buildDetailRow(Icons.file_present_outlined, "Project Code", project.code),
          _buildDetailRow(Icons.layers_outlined, "Project Area", project.area),
          _buildDetailRow(
            Icons.location_on_outlined,
            "Address",
            project.displayAddress,
            isMultiline: true,
          ),
          _buildDetailRow(
            Icons.apartment_outlined,
            "No. of Floors",
            project.numberOfFloors.toString(),
          ),
          _buildDetailRow(Icons.category_outlined, "Project type", project.projectType),
          _buildDetailRow(Icons.info_outline, "Project Status", project.status),
          _buildDetailRow(
            Icons.description_outlined,
            "Description",
            project.description,
            isMultiline: true,
          ),
          _buildDetailRow(
            Icons.approval_outlined,
            "Approval",
            project.approvalStatus.toUpperCase(),
          ),
          _buildDetailRow(
            Icons.note_alt_outlined,
            "Note",
            project.comment.isNotEmpty ? project.comment : "No comments available",
            isMultiline: true,
          ),
          // const SizedBox(height: 8),
          // _buildBarcodeSection(),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, {bool isMultiline = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: isMultiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade600),
          const SizedBox(width: 10),
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: MyTexts.regular14.copyWith(color: Colors.grey.shade600, fontSize: 13),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F8F9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                value,
                style: MyTexts.medium14.copyWith(color: Colors.black87, fontSize: 13),
                maxLines: isMultiline ? 5 : 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarcodeSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.view_column_outlined, size: 20, color: Colors.grey.shade600),
        const SizedBox(width: 10),
        SizedBox(
          width: 100,
          child: Text(
            "Bar-code",
            style: MyTexts.regular14.copyWith(color: Colors.grey.shade600, fontSize: 13),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            children: [
              CachedNetworkImage(
                imageUrl:
                    "https://www.pngkit.com/png/full/18-185449_barcode-clip-art-black-and-white-barcode.png",
                height: 80,
                width: double.infinity,
                fit: BoxFit.contain,
              ),
              Text("463-789-1234", style: MyTexts.medium16.copyWith(letterSpacing: 1)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConnectButton(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Obx(() {
        return OutlinedButton(
          onPressed: () {
            if (Get.find<CommonController>().checkGuestAndRedirect(context)) return;
            controller.showConnectConfirmationDialog();
          },
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xFF1B2F62)),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            backgroundColor: Colors.white,
          ),
          child: Text(
            'Connect',
            style: MyTexts.medium16.copyWith(
              color: const Color(0xFF1B2F62),
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      }),
    );
  }
}
