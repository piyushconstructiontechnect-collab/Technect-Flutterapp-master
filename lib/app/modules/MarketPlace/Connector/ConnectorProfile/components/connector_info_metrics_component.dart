import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ConnectorProfile/components/add_kyc_screen.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ConnectorProfile/components/edit_poc_profile.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ConnectorProfile/controllers/connector_profile_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ProjectDetails/controllers/edit_product_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ProjectDetails/models/connector_Project_model.dart';

class ConnectorInfoMetricsComponent extends StatelessWidget {
  const ConnectorInfoMetricsComponent({super.key});

  ConnectorProfileController get controller => Get.find<ConnectorProfileController>();

  EditProductController get editController => Get.find<EditProductController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final connectorProfile = controller.connectorProfile;
      final commonController = Get.find<CommonController>();
      final profileData = myPref.getProfileData();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// ✅ My Information Header
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),

            decoration: BoxDecoration(
              border: Border.all(color: MyColors.lightWhite, width: 0.5),
              borderRadius: const BorderRadius.all(Radius.circular(8)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('My Information', style: MyTexts.bold16.copyWith(color: MyColors.gray2E)),
                    // Remove edit icon for connectors as they now click the profile image
                    // GestureDetector(
                    //   onTap: () {
                    //     Get.to(() => EditProfile());
                    //   },
                    //   behavior: HitTestBehavior.translucent,
                    //   child: const Icon(Icons.edit, size: 18, color: Colors.black54),
                    // ),
                  ],
                ),

                SizedBox(height: 1.h),

                /// ✅ Info Rows
                _buildInfoRow(
                  icon: Icons.phone_outlined,
                  label: "Phone Number",
                  value: commonController.userPhone,
                ),

                // Divider(color: Colors.grey.shade100, height: 1),
                _buildInfoRow(
                  icon: Icons.badge_outlined,
                  label: "Designation",
                  value: commonController.userDesignation.isEmpty
                      ? "Connector"
                      : commonController.userDesignation,
                ),

                // Divider(color: Colors.grey.shade100, height: 1),
                _buildInfoRow(
                  icon: Icons.mail_outline_rounded,
                  label: "Email ID",
                  value: commonController.userEmail,
                ),
              ],
            ),
          ),

          // ---------- KYC Section ----------
          const Gap(15),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),

            decoration: BoxDecoration(
              border: Border.all(color: MyColors.lightWhite, width: 0.5),
              borderRadius: const BorderRadius.all(Radius.circular(8)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      "Aadhaar details",
                      // (connectorProfile != null &&
                      //         (connectorProfile.aadhaarNumber != null ||
                      //             connectorProfile.panNumber != null))
                      //     ? 'Aadhaar details'
                      //     : (commonController.bizGst.isNotEmpty ? 'GST details' : 'Aadhaar details'),
                      style: MyTexts.bold16.copyWith(color: MyColors.gray2E),
                    ),
                  ],
                ),
                SizedBox(height: 1.h),
                if (connectorProfile != null &&
                    (connectorProfile.aadhaarNumber != null ||
                        connectorProfile.panNumber != null)) ...[
                  // _buildInfoRow(
                  //   icon: Icons.phone_outlined,
                  //   label: "PAN Number",
                  //   value: connectorProfile.panNumber ?? "-",
                  // ),
                  // Divider(color: Colors.grey.shade100, height: 1),
                  _buildInfoRow(
                    icon: Icons.badge_outlined,
                    label: "Aadhaar Number",
                    value: _maskAadhaar(connectorProfile.aadhaarNumber),
                  ),
                ] else if (commonController.bizGst.isNotEmpty) ...[
                  // _buildInfoRow(
                  //   icon: Icons.phone_outlined,
                  //   label: "PAN Number",
                  //   value: connectorProfile?.panNumber ?? "-",
                  // ),

                  // Divider(color: Colors.grey.shade100, height: 1),
                  _buildInfoRow(
                    icon: Icons.description_outlined,
                    label: "Aadhaar Number",
                    value: _maskAadhaar(commonController.aadhaarNumber),
                  ),
                  _buildInfoRow(
                    icon: Icons.location_on_outlined,
                    label: "Address",
                    value: commonController.aadhaarAddress,
                  ),
                ] else ...[
                  GestureDetector(
                    onTap: () {
                      Get.to(() => AddKycScreen());
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: MyColors.grayEA),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                      child: Center(child: Text("+ Add Kyc", style: MyTexts.bold16)),
                    ),
                  ),
                ],
              ],
            ),
          ),

          SizedBox(height: 2.h),

          SizedBox(height: 1.h),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            decoration: BoxDecoration(
              border: Border.all(color: MyColors.lightWhite, width: 0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                if (controller.isPocLoading.value)
                  const Center(child: CircularProgressIndicator())
                else if (controller.pocDetails == null)
                  GestureDetector(
                    onTap: () {
                      Get.to(() => EditPocProfile(isNew: true));
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: MyColors.grayEA),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                      child: Center(child: Text("+ Add POC Details", style: MyTexts.bold16)),
                    ),
                  )
                else
                  (() {
                    final poc = controller.pocDetails!;

                    return Container(
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// 🔹 Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Point of Contact",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Get.delete<EditPocProfileController>(force: true);
                                  Get.to(() => EditPocProfile(poc: poc));
                                },
                                child: const Icon(Icons.edit, size: 18, color: Colors.black54),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          _buildInfoRow(
                            icon: Icons.badge_outlined,
                            label: "POC Name",
                            value: poc.pocName ?? "N/A",
                          ),
                          _buildInfoRow(
                            icon: Icons.work_outline,
                            label: "Designation",
                            value: poc.pocDesignation ?? "N/A",
                          ),
                          _buildInfoRow(
                            icon: Icons.phone_outlined,
                            label: "Phone Number",
                            value: poc.pocPhone ?? "N/A",
                          ),
                          _buildInfoRow(
                            icon: Icons.phone,
                            label: "Alternate Number",
                            value: poc.pocAlternatePhone ?? "N/A",
                          ),
                          _buildInfoRow(
                            icon: Icons.email_outlined,
                            label: "Email ID",
                            value: poc.pocEmail ?? "N/A",
                          ),
                        ],
                      ),
                    );
                  })(),
              ],
            ),
          ),

          // ---------- Project Section ----------
          // Padding(
          //   padding: const EdgeInsets.symmetric(vertical: 10),
          //   child: Row(
          //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //     children: [
          //       Text('Project details', style: MyTexts.bold16.copyWith(color: MyColors.gray2E)),
          //       const Spacer(),
          //       GestureDetector(
          //         onTap: () {
          //           Get.to(() => EditProjectView());
          //         },
          //         behavior: HitTestBehavior.translucent,
          //         child: const Icon(Icons.edit, size: 18, color: Colors.black54),
          //       ),
          //     ],
          //   ),
          // ),
          // if (editController.projectList.isEmpty)
          //   const Padding(
          //     padding: EdgeInsets.symmetric(vertical: 10),
          //     child: Text("No Project Found"),
          //   )
          // else
          //   ListView.builder(
          //     shrinkWrap: true,
          //     physics: const NeverScrollableScrollPhysics(),
          //     itemCount: editController.projectList.length,
          //     itemBuilder: (context, index) {
          //       final project = editController.projectList[index];

          //       return Padding(
          //         padding: const EdgeInsets.only(bottom: 12),
          //         child: _buildProjectDetails(project),
          //       );
          //     },
          //   ),
          SizedBox(height: 0.5.h),
        ],
      );
    });
  }

  Widget _buildInfoRow({required IconData icon, required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          /// Icon
          Icon(icon, size: 18, color: Colors.grey.shade500),

          const SizedBox(width: 12),

          /// Label
          SizedBox(
            width: 110,
            child: Text(label, style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
          ),

          /// Value
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildRow({String? data, required String title}) {
    return Row(
      children: [
        Text(title, style: MyTexts.medium14.copyWith(color: MyColors.grayA5)),
        const Spacer(),
        Text(data ?? "", style: MyTexts.medium15.copyWith(color: MyColors.gray2E)),
      ],
    );
  }

  Widget _buildProjectDetails(ConnectorProject project) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MyColors.white,
        border: Border.all(color: MyColors.grayEA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildRow(title: "Project Name", data: project.name),
          const Gap(6),
          buildRow(title: "Project Code", data: project.code),
          const Gap(6),
          buildRow(title: "Area", data: project.area),
          const Gap(6),
          buildRow(title: "Project Type", data: project.projectType),
          const Gap(6),
          buildRow(title: "No. of floor", data: project.numberOfFloors.toString()),
          const Gap(6),
          buildRow(title: "Project Status", data: project.status),
        ],
      ),
    );
  }

  String _maskAadhaar(String? number) {
    if (number == null || number.isEmpty) return "XXXX-XXXX-1234";
    final cleanNumber = number.replaceAll(RegExp(r'\s+|-'), '');
    if (cleanNumber.length < 4) return number;
    final lastFour = cleanNumber.substring(cleanNumber.length - 4);
    return "XXXX-XXXX-$lastFour";
  }
}
