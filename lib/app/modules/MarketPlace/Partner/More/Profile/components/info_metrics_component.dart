import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ConnectorProfile/components/edit_poc_profile.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/Profile/components/edit_profile.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/Profile/controllers/profile_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/Profile/editProfile/controller/edit_profile_controller.dart';
import 'package:readmore/readmore.dart';

class InfoMetricsComponent extends StatelessWidget {
  InfoMetricsComponent({super.key});

  final ProfileController controller = Get.find<ProfileController>();
  final CommonController _commonController = Get.find<CommonController>();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Personal Information Section
        Obx(() {
          // Explicitly access observable to ensure tracking
          final name = controller.userName;
          final image = controller.userImage;
          
          return _buildSectionHeader(
            imageUrl: image,
            title: name.isNotEmpty ? name : "User Information",
            isUser: true,
          );
        }),
        _buildInfoCard("Information", [
          _buildInfoRow("Full Name", controller.userName),
          _buildInfoRow("Email", controller.userEmail),
          _buildInfoRow("Phone", controller.userPhone),
          Obx(
            () => _buildInfoRow(
              "Designation",
              controller.userDesignation.isNotEmpty
                  ? controller.userDesignation
                  : controller.selectedValue.value,
            ),
          ),
        ], onEdit: () => Get.to(() => EditProfile())),
        const Gap(16),

        // Business Metrics Section
        Obx(() {
          // Explicitly access observables to ensure tracking
          final profileValue = _commonController.profileData.value;
          final merchant = profileValue.data?.merchantProfile;
          final bm = controller.businessModel.value;

          return _buildSectionHeader(
            imageUrl: merchant?.merchantLogo ?? bm.image,
            title: merchant?.businessName ?? bm.businessName ?? "Business Metrics",
          );
        }),

        _buildBusinessMetricsContent(),
        const Gap(16),

        // Point of Contact Section
        _buildPointOfContactContent(),
        const Gap(16),

        // Business Hours Section
        _buildBusinessHoursSection(),
        const Gap(32),
      ],
    );
  }

  Widget _buildSectionHeader({String? imageUrl, required String title, bool isUser = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: MyColors.grayEA,
            child: (imageUrl != null && imageUrl.isNotEmpty)
                ? ClipOval(
                    child: getImageView(
                      finalUrl: imageUrl.startsWith('http')
                          ? imageUrl
                          : "${APIConstants.bucketUrl}$imageUrl",
                      height: 60,
                      width: 60,
                      fit: BoxFit.cover,
                    ),
                  )
                : const Icon(Icons.person, color: MyColors.grayA5, size: 30),
          ),
          const Gap(12),
          Expanded(
            child: isUser
                ? RichText(
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: _commonController.userName.capitalizeFirst ?? '',
                          style: MyTexts.medium16.copyWith(
                            color: MyColors.fontBlack,
                            fontFamily: MyTexts.SpaceGrotesk,
                          ),
                        ),
                      ],
                    ),
                  )
                : Text(title, style: MyTexts.bold18.copyWith(color: MyColors.gray2E)),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, List<Widget> children, {VoidCallback? onEdit}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: MyColors.grayEA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: MyTexts.bold16.copyWith(color: MyColors.gray2E)),
              if (onEdit != null)
                GestureDetector(
                  onTap: onEdit,
                  child: const Icon(Icons.edit, size: 18, color: Colors.black54),
                ),
            ],
          ),
          const Gap(12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: MyTexts.medium14.copyWith(color: MyColors.grayA5)),
          ),
          const Text(":  "),
          Expanded(
            flex: 3,
            child: Text(
              (value == null || value.isEmpty) ? "N/A" : value,
              style: MyTexts.medium15.copyWith(color: MyColors.gray2E),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBusinessMetricsContent() {
    return Obx(() {
      // Explicitly access observables to ensure tracking
      final profileValue = _commonController.profileData.value;
      final merchant = profileValue.data?.merchantProfile;
      final bm = controller.businessModel.value;
      
      final businessName = merchant?.businessName ?? bm.businessName;
      final gstin = merchant?.gstinNumber ?? bm.gstinNumber;

      if ((businessName == null || businessName.isEmpty) && (gstin == null || gstin.isEmpty)) {
        return _buildInfoCard("Business Metrics", [
          Center(
            child: GestureDetector(
              onTap: () => Get.toNamed(Routes.EDIT_PROFILE),
              child: Text(
                "+ Add Business Details",
                style: MyTexts.bold16.copyWith(color: MyColors.grey),
              ),
            ),
          ),
        ]);
      }
      return _buildInfoCard("Business Metrics", [
        _buildInfoRow("Company Name", businessName),
        _buildInfoRow("GSTIN", gstin),
        _buildInfoRow("Website", merchant?.businessWebsite ?? merchant?.website ?? bm.website),
        _buildInfoRow("Business Email", merchant?.businessEmail ?? bm.businessEmail),
        _buildInfoRow(
          "Contact Number",
          merchant?.businessContactNumber ?? bm.businessContactNumber,
        ),
        _buildInfoRow("Establishment Year", merchant?.yearsInBusiness?.toString() ?? bm.year),
        Obx(() {
          return _buildAddressRow("Address", _commonController.bizAddress);
        }),
      ], onEdit: () {
          final merchant = profileValue.data?.merchantProfile;
          Get.delete<EditProfileControllerr>(force: true);
          Get.toNamed(Routes.EDIT_PROFILE, arguments: merchant);
        });
    });
  }

  Widget _buildAddressRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: MyTexts.medium14.copyWith(color: MyColors.grayA5)),
          ),
          const Text(":  "),
          Expanded(
            flex: 3,
            child: ReadMoreText(
              value ?? "N/A",
              trimMode: TrimMode.Line,
              colorClickableText: MyColors.primary,
              trimCollapsedText: 'View More',
              trimExpandedText: ' Show less',
              style: MyTexts.medium15.copyWith(color: MyColors.gray2E),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPointOfContactContent() {
    return Obx(() {
      // Explicitly access observables to ensure tracking
      final role = myPref.role.val.toLowerCase();
      final partnerProfile = _commonController.profileData.value;
      // Access to ensure tracking even if unused in some paths

      String? name, designation, email, phone;

      // Unify data discovery using CommonController as source of truth
      if (role == 'partner') {
        final merchant = partnerProfile.data?.merchantProfile;
        final poc = merchant?.pointOfContact;

        name = poc?.name;
        designation = poc?.relation;
        email = poc?.email;
        phone = poc?.phoneNumber;
      }
      //else {
      //   // Connector/Other roles use profileDataM branch
      //   final merchantM = _commonController.profileDataM.value.merchantProfile;
      //   final pocM = merchantM?.pocDetails;

      //   name = pocM?.pocName ?? pocM?.name;
      //   designation = pocM?.pocDesignation ?? pocM?.relation;
      //   email = pocM?.pocEmail ?? pocM?.email;
      //   phone = pocM?.pocPhone ?? pocM?.phoneNumber;
      // }

      // 🔍 ROBUST FALLBACK: If primary fields are empty, check if we have any data at all
      if ((name == null || name.isEmpty) && (phone == null || phone.isEmpty)) {
        return _buildInfoCard("Point of Contact", [
          Center(
            child: GestureDetector(
              onTap: () => Get.to(() => EditPocProfile(isNew: true, role: role)),
              child: Text(
                "+ Add POC Details",
                style: MyTexts.bold16.copyWith(color: MyColors.grey),
              ),
            ),
          ),
        ]);
      }

      return _buildInfoCard(
        "Point of Contact",
        [
          _buildInfoRow("Name", name),
          _buildInfoRow("Designation", designation),
          _buildInfoRow("Email", email),
          _buildInfoRow("Contact Number", phone),
        ],
        onEdit: () {
          final merchant = partnerProfile.data?.merchantProfile;
          final poc = merchant?.pointOfContact;
          Get.delete<EditPocProfileController>(force: true);
          Get.to(() => EditPocProfile(role: role, poc: poc));
        },
      );
    });
  }

  Widget _buildBusinessHoursSection() {
    return Obx(() {
      // Explicitly access the RxList to ensure tracking
      final hours = controller.businessHoursData1.toList();
      
      return _buildInfoCard(
        "Business Hours",
        [
          if (hours.isEmpty)
            const Center(child: Text("No business hours set"))
          else
            Column(
              children: hours.map((data) {
                final dayIndex = data.keys.first;
                final dayData = data.values.first;
                final dayNames = [
                  "Monday",
                  "Tuesday",
                  "Wednesday",
                  "Thursday",
                  "Friday",
                  "Saturday",
                  "Sunday",
                ];
                final dayName = dayIndex < dayNames.length ? dayNames[dayIndex] : "Unknown";
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(dayName, style: MyTexts.medium14.copyWith(color: MyColors.grayA5)),
                      Text(
                        (dayData?.closed == false)
                            ? "${dayData?.open} - ${dayData?.close}"
                            : "Closed",
                        style: MyTexts.medium14.copyWith(
                          color: (dayData?.closed == false) ? MyColors.gray2E : MyColors.red33,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
        onEdit: () async {
          final result = await Get.toNamed(Routes.BUSINESS_HOURS);
          if (result == true) {
            controller.fetchProfileSummaryData(forceRefresh: true);
          }
        },
      );
    });
  }
}
