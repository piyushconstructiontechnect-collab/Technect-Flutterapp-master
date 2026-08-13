import 'package:construction_technect/app/core/utils/common_appbar.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ConnectorProfile/components/connector_info_metrics_component.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ConnectorProfile/controllers/connector_profile_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ConnectorProfile/views/project_list_view.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/Profile/components/edit_profile.dart';

class ConnectorProfileView extends GetView<ConnectorProfileController> {
  const ConnectorProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final CommonController commonController = Get.find<CommonController>();

    return Scaffold(
      backgroundColor: MyColors.white,
      body: Padding(
        padding: EdgeInsets.zero,
        child: Stack(
          children: [
            // Container(
            //   width: double.infinity,
            //   height: double.infinity,
            //   decoration: const BoxDecoration(
            //     image: DecorationImage(image: AssetImage(Asset.moreIBg), fit: BoxFit.cover),
            //   ),
            // ),
            Column(
              children: [
                CommonAppBar(
                  backgroundColor: Colors.transparent,
                  title: const Text('Manage Profile'),
                  isCenter: false,
                  leading: GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: const Padding(
                      padding: EdgeInsets.zero,
                      child: Icon(Icons.arrow_back_sharp, color: Colors.black, size: 20),
                    ),
                  ),
                  // actions: const [
                  //   Icon(Icons.more_vert)
                  // ],
                ),

                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Obx(() => _buildProfileHeader(commonController)),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: ConnectorInfoMetricsComponent(),
                        ),
                        const Gap(20),
                        const ProjectListView(),
                        const Gap(20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(CommonController controller) {
    final String imageUrl = controller.userImage;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.to(() => EditProfile()),
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                _buildAvatar(imageUrl),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: MyColors.white,
                    shape: BoxShape.circle,
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
                    ],
                  ),
                  child: SvgPicture.asset(Asset.edit, height: 12, width: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    controller.userName.capitalizeFirst ?? '',
                    style: MyTexts.medium16.copyWith(
                      color: MyColors.fontBlack,
                      fontFamily: MyTexts.SpaceGrotesk,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.verified_outlined, size: 18, color: Color(0xFF1B2F62)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(String? imageUrl) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFD4AF37), width: 0.5),
      ),
      child: ClipOval(
        child: (imageUrl != null && imageUrl.isNotEmpty)
            ? getImageView(
                finalUrl: imageUrl, // getImageView handles the bucketUrl logic
                fit: BoxFit.cover,
                height: 60,
                width: 60,
              )
            : const Icon(Icons.person, size: 34, color: MyColors.fontBlack),
      ),
    );
  }
}
