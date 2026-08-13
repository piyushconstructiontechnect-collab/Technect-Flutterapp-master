import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ConnectorProfile/bindings/connector_profile_binding.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ConnectorProfile/views/connector_profile_view.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/Profile/bindings/profile_binding.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/Profile/views/profile_view.dart';

class MyProfileView extends StatelessWidget {
  const MyProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final CommonController commonController = Get.find<CommonController>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context),
      body: Obx(() {
        // Explicitly access reactive variables to ensure Obx records the dependency
        final userEmail = commonController.userEmail;
        final profileImage = commonController.userImage;
        String designation = commonController.userDesignation;
        
        // Use of commonController.profileData.value triggers reactivity if getters don't
        final _ = commonController.profileData.value;
        
        // If we are in "Switching" mode, we want to see Merchant context
        if (Get.arguments?['isSwitch'] == true) {
          designation = "Merchant";
        }

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Profile Header ───────────────────────────
              _buildProfileHeader(userEmail, designation, profileImage, commonController),
              const SizedBox(height: 8),

              // ─── Account ──────────────────────────────────
              _buildSectionLabel("Account"),
              _buildMenuItem(
                icon: Icons.manage_accounts_outlined,
                label: "Manage Profile",
                onTap: () {
                  final bool isSwitch = Get.arguments?['isSwitch'] == true;
                  final bool showConnectorProfile = myPref.role.val == "connector" && !isSwitch;
                  
                  if (showConnectorProfile) {
                    Get.to(() => const ConnectorProfileView(), binding: ConnectorProfileBinding());
                  } else {
                    Get.to(() => ProfileView(), binding: ProfileBinding());
                  }
                },
              ),
              if(myPref.role.val != "connector")
              _buildMenuItem(
                icon: Icons.group_outlined,
                label: "Teams",
                onTap: () => Get.toNamed(Routes.ROLE_MANAGEMENT),
              ),
              _buildMenuItem(
                icon: Icons.lock_outline,
                label: "Accounts & Password",
                onTap: () => Get.toNamed(Routes.SETTING),
              ),
              _buildMenuItem(
                icon: Icons.location_on_outlined,
                label: "Shipping Location",
                onTap: () => Get.toNamed(Routes.DELIVERY_LOCATION),
              ),

              // _buildMenuItem(
              //   icon: Icons.notifications_outlined,
              //   label: "Notifications",
              //   onTap: () => Get.toNamed(Routes.NOTIFICATIONS),
              // ),
              const SizedBox(height: 8),

              // ─── Preferences ──────────────────────────────
              // _buildSectionLabel("Preferences"),
              // _buildMenuItem(
              //   icon: Icons.list_alt_outlined,
              //   label: "Your Activity",
              //   onTap: () => Get.toNamed(Routes.APPROVAL_INBOX),
              // ),
              // _buildMenuItem(
              //   icon: Icons.bar_chart_outlined,
              //   label: "Report",
              //   onTap: () => Get.toNamed(Routes.REPORT, arguments: {"isReport": true}),
              // ),
              if (myPref.role.val == "connector" && Get.arguments?['isSwitch'] != true)
                _buildMenuItem(
                  icon: Icons.inventory_2_outlined,
                  label: "Wishlist",
                  onTap: () => Get.toNamed(Routes.WISH_LIST),
                )
              else
                _buildMenuItem(
                  icon: Icons.inventory_2_outlined,
                  label: "Inventory",
                  onTap: () => Get.toNamed(Routes.INVENTORY),
                ),
              // _buildMenuItem(
              //   icon: Icons.play_circle_outline,
              //   label: "Tutorials",
              //   onTap: () => Get.toNamed(Routes.FAQ),
              // ),
              // _buildMenuItem(
              //   icon: Icons.chat_bubble_outline,
              //   label: "Feedback",
              //   onTap: () => Get.toNamed(Routes.FEEDBACK_VIEW),
              // ),

              // const SizedBox(height: 8),

              // ─── Support ──────────────────────────────────
              _buildSectionLabel("Support"),
              // _buildMenuItem(icon: Icons.info_outline, label: "About Us", onTap: () {}),
              _buildMenuItem(
                icon: Icons.help_outline,
                label: "F.A.Q'S",
                onTap: () => Get.toNamed(Routes.FAQ),
              ),
              // _buildMenuItem(
              //   icon: Icons.article_outlined,
              //   label: "News",
              //   onTap: () => Get.toNamed(Routes.NEWS),
              // ),
              _buildMenuItem(
                icon: Icons.card_giftcard_outlined,
                label: "Refer & Earn",
                onTap: () => Get.toNamed(Routes.REFER_EARN),
              ),
              // _buildMenuItem(
              //   icon: Icons.headset_mic_outlined,
              //   label: "Help Center",
              //   onTap: () => Get.to(() => CustomerSupportView()),
              // ),
              _buildMenuItem(
                icon: Icons.privacy_tip_outlined,
                label: "Privacy Policy",
                onTap: () => Get.toNamed(Routes.PRIVACY_POLICY),
              ),
              _buildMenuItem(
                icon: Icons.description_outlined,
                label: "Terms & Conditions",
                onTap: () => Get.toNamed(Routes.TERMS_CONDITION),
              ),
              const SizedBox(height: 32),
            ],
          ),
        );
      }),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leadingWidth: 56,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black, size: 22),
        onPressed:() {
          // Get.back();
          Navigator.pop(context);
        },
      ),
      title: Text(
        "My Profile",
        style: MyTexts.medium18.copyWith(color: Colors.black, fontWeight: FontWeight.bold),
      ),
      centerTitle: true,
      // actions: [
      //   IconButton(
      //     icon: const Icon(Icons.more_vert, color: Colors.black),
      //     onPressed: () {},
      //   ),
      // ],
    );
  }

  Widget _buildProfileHeader(
    String email,
    String roleName,
    String? imageUrl,
    CommonController controller,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Row(
        children: [
          _buildAvatar(imageUrl),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: RichText(
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: controller.userName.capitalizeFirst ?? '',
                              style: MyTexts.medium16.copyWith(
                                color: MyColors.fontBlack,
                                fontFamily: MyTexts.SpaceGrotesk,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.verified_outlined, size: 18, color: Color(0xFF1B2F62)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(roleName, style: MyTexts.regular14.copyWith(color: Colors.grey.shade600)),
                const SizedBox(height: 2),
                Text(
                  email,
                  style: MyTexts.regular14.copyWith(color: Colors.grey.shade600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: MyColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.stars, color: MyColors.primary, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        "${controller.profileData.value.data?.referral?.totalReferrals ?? 0} Referrals",
                        style: MyTexts.bold12.copyWith(color: MyColors.primary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(String? imageUrl) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFD4AF37), width: 2.5),
      ),
      child: ClipOval(
        child: (imageUrl != null && imageUrl.isNotEmpty)
            ? getImageView(
                finalUrl: imageUrl.startsWith('http')
                    ? imageUrl
                    : "${APIConstants.bucketUrl}$imageUrl",
                fit: BoxFit.cover,
              )
            : const Icon(Icons.person, size: 40, color: MyColors.fontBlack),
        // : Image.asset(Asset.profil, fit: BoxFit.cover),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
      child: Text(label, style: MyTexts.regular14.copyWith(color: Colors.grey.shade500)),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFF5F5F5))),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Icon(icon, size: 22, color: Colors.black87),
              const SizedBox(width: 16),
              Expanded(
                child: Text(label, style: MyTexts.regular14.copyWith(color: Colors.black87)),
              ),
              const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.black54),
            ],
          ),
        ),
      ),
    );
  }
}
