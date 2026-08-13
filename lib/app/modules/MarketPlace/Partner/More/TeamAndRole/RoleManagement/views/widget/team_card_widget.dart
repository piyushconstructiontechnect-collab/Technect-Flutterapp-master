import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TeamAndRole/RoleManagement/components/delete_team_dialog.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TeamAndRole/RoleManagement/controllers/role_management_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TeamAndRole/RoleManagement/models/GetTeamListModel.dart';

class TeamCardWidget extends StatelessWidget {
  final TeamListData user;
  const TeamCardWidget({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(color: MyColors.grayEA.withOpacity(0.5)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile Photo with Ring
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: user.isActive == true
                            ? MyColors.primary.withOpacity(0.2)
                            : Colors.grey.withOpacity(0.2),
                        width: 2,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 28,
                      backgroundColor: MyColors.grayF7,
                      backgroundImage: (user.profilePhotoUrl ?? "").isNotEmpty
                          ? NetworkImage(user.profilePhotoUrl!)
                          : const AssetImage(Asset.aTeam) as ImageProvider,
                    ),
                  ),
                  const Gap(16),
                  // User Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                "${user.firstName ?? ''} ${user.lastName ?? ''}",
                                style: MyTexts.bold16.copyWith(color: MyColors.gray2E),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            _buildActionButtons(context),
                          ],
                        ),
                        const Gap(4),
                        _buildContactInfo(Icons.email_outlined, user.emailId ?? ''),
                        const Gap(4),
                        _buildContactInfo(Icons.phone_android_outlined, user.mobileNumber ?? ''),
                        const Gap(10),
                        // Role Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: MyColors.primary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            user.roleTitle ?? 'Team Member',
                            style: MyTexts.medium12.copyWith(
                              color: MyColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Bottom Status Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: user.isActive == true ? const Color(0xFFF0FDF4) : const Color(0xFFFEF2F2),
                border: Border(top: BorderSide(color: Colors.black.withOpacity(0.02))),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: user.isActive == true
                          ? const Color(0xFF22C55E)
                          : const Color(0xFFEF4444),
                    ),
                  ),
                  const Gap(8),
                  Text(
                    user.isActive == true ? "Active Member" : "Inactive Member",
                    style: MyTexts.medium12.copyWith(
                      color: user.isActive == true
                          ? const Color(0xFF166534)
                          : const Color(0xFF991B1B),
                      fontSize: 11,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    "Added on ${user.createdAt?.split('T').first ?? '--'}",
                    style: MyTexts.medium12.copyWith(color: Colors.grey.shade500, fontSize: 10),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactInfo(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 14, color: MyColors.gray54),
        const Gap(6),
        Expanded(
          child: Text(
            label,
            style: MyTexts.medium12.copyWith(color: MyColors.gray54),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildIconAction(
          icon: Asset.edit,
          onTap: () {
            Get.toNamed(Routes.ADD_TEAM, arguments: {"data": user});
          },
        ),
        const Gap(8),
        _buildIconAction(
          icon: Asset.remove,
          onTap: () {
            DeleteTeamDialog.showDeleteTeamDialog(context, user, () {
              Get.find<RoleManagementController>().deleteTeamMember(user.id!);
            });
          },
          isDelete: true,
        ),
      ],
    );
  }

  Widget _buildIconAction({
    required String icon,
    required VoidCallback onTap,
    bool isDelete = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.translucent,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isDelete ? Colors.red.withOpacity(0.05) : MyColors.grayF7,
          borderRadius: BorderRadius.circular(8),
        ),
        child: SvgPicture.asset(
          icon,
          width: 16,
          height: 16,
          colorFilter: ColorFilter.mode(isDelete ? Colors.red : MyColors.gray2E, BlendMode.srcIn),
        ),
      ),
    );
  }
}
