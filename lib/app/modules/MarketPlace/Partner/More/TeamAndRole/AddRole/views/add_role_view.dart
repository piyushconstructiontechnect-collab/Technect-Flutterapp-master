import 'package:construction_technect/app/core/utils/common_appbar.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TeamAndRole/AddRole/controllers/add_role_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TeamAndRole/AddRole/models/permissions_model.dart';
import 'package:shimmer/shimmer.dart';

class AddRoleView extends GetView<AddRoleController> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: hideKeyboard,
      child: Scaffold(
        backgroundColor: MyColors.white,
        appBar: CommonAppBar(
          backgroundColor: Colors.transparent,
          title: Text(controller.isEdit.value ? "Edit Role" : "Add  Role"),
          isCenter: false,
          onTap: () {
            Navigator.pop(context);
          },
        ),
        body: LoaderWrapper(
          isLoading: controller.isSaving,
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                height: double.infinity,
                decoration: const BoxDecoration(
                  image: DecorationImage(image: AssetImage(Asset.moreIBg), fit: BoxFit.cover),
                ),
              ),
              Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Form(
                              key: controller.formKey,
                              child: Column(
                                children: [
                                  CommonTextField(
                                    headerText: 'Role Title',
                                    hintText: "Enter the role",
                                    controller: controller.roleController,
                                    validator: (val) {
                                      if ((val ?? "").isEmpty) {
                                        return "Please enter the role";
                                      }
                                      return null;
                                    },
                                  ),
                                  SizedBox(height: 2.h),
                                  CommonTextField(
                                    headerText: 'Role Description',
                                    hintText: "Please add description",
                                    maxLine: 4,
                                    validator: (val) {
                                      if ((val ?? "").isEmpty) {
                                        return "Please enter the description";
                                      }
                                      return null;
                                    },
                                    controller: controller.roleDescription,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              'Functionalities',
                              style: MyTexts.medium15.copyWith(color: MyColors.gray2E),
                            ),
                            SizedBox(height: 1.2.h),
                            /*Obx(() {
                              return Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: controller.groupedPermissions.entries.map((
                                  item,
                                ) {
                                  return _buildFunctionalityChip(
                                    label: item!.value!.,
                                    keyValue: item!.key!,
                                    controller: controller,
                                  );
                                }).toList(),
                              );
                            }),*/
                            Obx(() {
                              if (controller.groupedPermissions.isEmpty) {
                                return _buildSkeleton();
                              }

                              return ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: controller.groupedPermissions.length,
                                itemBuilder: (context, index) {
                                  final entry = controller.groupedPermissions.entries.elementAt(
                                    index,
                                  );
                                  final String category = entry.key;
                                  final List<UserPermissions?> permissions = entry.value;

                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Category Header
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade50,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              category.toUpperCase(),
                                              style: MyTexts.bold14.copyWith(
                                                color: MyColors.primary,
                                              ),
                                            ),
                                            Row(
                                              children: [
                                                Text("Select All", style: MyTexts.regular12),
                                                const Gap(4),
                                                Obx(() {
                                                  final bool allSelected = permissions.every(
                                                    (p) => controller.selected[p!.id] == true,
                                                  );
                                                  return Transform.scale(
                                                    scale: 0.8,
                                                    child: Checkbox(
                                                      value: allSelected,
                                                      activeColor: MyColors.primary,
                                                      onChanged: (val) {
                                                        controller.selectAllCategory(
                                                          category,
                                                          val!,
                                                        );
                                                      },
                                                    ),
                                                  );
                                                }),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Gap(8),

                                      // Permissions List for this category
                                      ...permissions.map((perm) {
                                        return Obx(() {
                                          final bool isSelected =
                                              controller.selected[perm!.id] ?? false;
                                          return Container(
                                            margin: const EdgeInsets.only(bottom: 8),
                                            decoration: BoxDecoration(
                                              color: isSelected
                                                  ? MyColors.primary.withOpacity(0.05)
                                                  : Colors.white,
                                              border: Border.all(
                                                color: isSelected
                                                    ? MyColors.primary
                                                    : Colors.grey.shade200,
                                              ),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: CheckboxListTile(
                                              value: isSelected,
                                              activeColor: MyColors.primary,
                                              onChanged: (val) {
                                                controller.togglePermission(perm.id ?? "", val!);
                                              },
                                              title: Text(
                                                perm.name ?? "",
                                                style: MyTexts.bold14.copyWith(
                                                  color: isSelected
                                                      ? MyColors.primary
                                                      : Colors.black87,
                                                ),
                                              ),
                                              subtitle: Text(
                                                perm.description ?? "",
                                                style: MyTexts.regular12.copyWith(
                                                  color: Colors.black54,
                                                ),
                                              ),
                                              controlAffinity: ListTileControlAffinity.leading,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                            ),
                                          );
                                        });
                                      }),

                                      const Gap(16),
                                      const Divider(),
                                      const Gap(8),
                                    ],
                                  );
                                },
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Obx(() {
            return RoundedButton(
              buttonName: controller.isSaving.value
                  ? (controller.isEdit.value ? 'Updating...' : 'Adding...')
                  : (controller.isEdit.value ? 'Update' : 'Add'),
              color: controller.isSaving.value ? MyColors.grayEA : null,
              onTap: controller.isSaving.value
                  ? null
                  : () async {
                      if (controller.formKey.currentState!.validate()) {
                        await controller.saveRole();
                      }
                    },
            );
          }),
        ),
      ),
    );
  }

  Widget _buildFunctionalityChip({
    required String label,
    required String keyValue,
    required AddRoleController controller,
  }) {
    return Obx(() {
      final isSelected = controller.isFunctionalitySelected(keyValue);

      final backgroundColor = isSelected ? const Color(0xFFE1FFD4) : const Color(0xFFF7F7F7);
      final borderColor = isSelected ? const Color(0xFFC3E7C2) : const Color(0xFFEAEAEA);

      return GestureDetector(
        onTap: () => controller.toggleFunctionality(keyValue),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: backgroundColor,
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(isSelected ? Icons.check : Icons.circle_outlined, size: 12, color: Colors.black),
              const SizedBox(width: 6),
              Text(label, style: MyTexts.medium15.copyWith(fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildSkeleton() {
    return Column(
      children: List.generate(3, (index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 150,
                height: 20,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 12),
              ...List.generate(3, (i) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  width: double.infinity,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                );
              }),
              const SizedBox(height: 16),
            ],
          ),
        );
      }),
    );
  }
}
