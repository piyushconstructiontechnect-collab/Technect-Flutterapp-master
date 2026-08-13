import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TeamAndRole/RoleManagement/components/delete_team_dialog.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TeamAndRole/RoleManagement/controllers/role_management_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TeamAndRole/RoleManagement/models/GetAllRoleModel.dart';

class RoleCard extends StatelessWidget {
  final GetAllRole role;

  const RoleCard({super.key, required this.role});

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
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left Accent & Icon Area
              Container(
                width: 70,
                decoration: BoxDecoration(color: MyColors.primary.withOpacity(0.05)),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: MyColors.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.shield_outlined, color: MyColors.primary, size: 24),
                  ),
                ),
              ),

              // Content Area
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              role.roleName?.capitalizeFirst ?? 'Standard Role',
                              style: MyTexts.bold16.copyWith(color: MyColors.gray2E),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const Gap(8),
                          _buildActionButtons(context),
                        ],
                      ),
                      const Gap(4),
                      Text(
                        role.description ?? 'No description provided for this role.',
                        style: MyTexts.medium12.copyWith(color: MyColors.gray54, height: 1.4),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Gap(12),
                      Row(
                        children: [
                          _buildStatChip(
                            icon: Icons.vpn_key_outlined,
                            label: "${role.permissions?.length ?? 0} Permissions",
                            color: const Color(0xFF6366F1),
                          ),
                          const Gap(8),
                          _buildStatChip(
                            icon: Icons.group_outlined,
                            label: "View Access",
                            color: const Color(0xFF10B981),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildIconAction(
          icon: Asset.edit,
          onTap: () async {
            final result = await Get.toNamed(
              Routes.ADD_ROLE,
              arguments: {"isEdit": true, "data": role},
            );
            if (result == true) {
              Get.find<RoleManagementController>().fetchRoles();
            }
          },
        ),
        const Gap(8),
        _buildIconAction(
          icon: Asset.remove,
          onTap: () {
            DeleteRoleDialog.showDeleteRoleDialog(context, () {
              Get.find<RoleManagementController>().deleteRole(role.id ?? "");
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

  Widget _buildStatChip({required IconData icon, required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const Gap(4),
          Text(label, style: MyTexts.medium12.copyWith(color: color, fontSize: 10)),
        ],
      ),
    );
  }
}
