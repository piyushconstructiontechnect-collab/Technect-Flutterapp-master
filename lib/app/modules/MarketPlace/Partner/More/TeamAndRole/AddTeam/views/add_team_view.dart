import 'package:construction_technect/app/core/utils/app_validate.dart';
import 'package:construction_technect/app/core/utils/common_appbar.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/widgets/common_dropdown.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TeamAndRole/AddTeam/controllers/add_team_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TeamAndRole/RoleManagement/components/delete_team_dialog.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TeamAndRole/RoleManagement/models/GetAllRoleModel.dart';

class AddTeamView extends GetView<AddTeamController> {
  @override
  Widget build(BuildContext context) {
    return LoaderWrapper(
      isLoading: controller.isLoading,
      child: GestureDetector(
        onTap: hideKeyboard,
        child: Scaffold(
          backgroundColor: MyColors.white,
          body: Stack(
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
                  CommonAppBar(
                    backgroundColor: Colors.transparent,
                    title: Text(controller.isEdit.value ? "Edit Team" : "Add Team"),
                    isCenter: false,
                    leading: GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: const Padding(
                        padding: EdgeInsets.zero,
                        child: Icon(Icons.arrow_back_ios_new_sharp, color: Colors.black, size: 20),
                      ),
                    ),
                    actions: controller.isEdit.value
                        ? [
                            GestureDetector(
                              onTap: () {
                                DeleteTeamDialog.showDeleteTeamDialog(
                                  context,
                                  controller.teamDetailsModel.value,
                                  () {
                                    controller.deleteTeamMember(
                                      controller.teamDetailsModel.value.id!,
                                    );
                                    Navigator.pop(context);
                                  },
                                );
                              },
                              behavior: HitTestBehavior.translucent,
                              child: SvgPicture.asset(Asset.remove),
                            ),
                          ]
                        : null,
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: controller.formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /* Removed profile photo selection to match only the requested fields */
                            if (!controller.isEdit.value) ...[
                              const Gap(16),
                              SizedBox(height: 2.h),
                              CommonTextField(
                                hintText: "Enter your first name",
                                headerText: 'First Name',
                                isRed: true,
                                controller: controller.fNameController,
                                autofillHints: const [AutofillHints.givenName],
                                inputFormatters: [
                                  LengthLimitingTextInputFormatter(30),
                                  NameInputFormatter(),
                                ],
                                validator: (value) => validateName(value, fieldName: "first name"),
                              ),
                              SizedBox(height: 2.h),
                              CommonTextField(
                                hintText: "Enter your last name",
                                headerText: 'Last Name',
                                isRed: true,
                                controller: controller.lNameController,
                                autofillHints: const [AutofillHints.familyName],
                                inputFormatters: [
                                  LengthLimitingTextInputFormatter(30),
                                  NameInputFormatter(),
                                ],
                                validator: (value) => validateName(value, fieldName: "last name"),
                              ),
                              SizedBox(height: 2.h),
                              Focus(
                                onFocusChange: (hasFocus) {
                                  if (!hasFocus) {
                                    final email = controller.emialIdController.text;
                                    final formatError = Validate.validateEmail(email);
                                    if (formatError == null) {
                                      controller.validateEmailAvailability(email);
                                    } else {
                                      controller.emailError.value = "";
                                    }
                                  }
                                },
                                child: CommonTextField(
                                  hintText: "Enter your email address",
                                  headerText: 'Email ID',
                                  isRed: true,
                                  controller: controller.emialIdController,
                                  keyboardType: TextInputType.emailAddress,
                                  autofillHints: const [AutofillHints.email],
                                  inputFormatters: [
                                    LengthLimitingTextInputFormatter(150),
                                    EmailInputFormatter(),
                                  ],
                                  validator: (value) => Validate.validateEmail(value),
                                  onChange: (value) {
                                    controller.emailError.value = "";
                                  },
                                ),
                              ),
                              Obx(() {
                                if (controller.emailError.value.isNotEmpty) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(
                                      controller.emailError.value,
                                      style: const TextStyle(color: Colors.red, fontSize: 12),
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              }),
                              SizedBox(height: 2.h),
                              CommonTextField(
                                hintText: "Enter your phone number",
                                headerText: 'Phone number',
                                isRed: true,
                                controller: controller.phoneNumberController,
                                keyboardType: TextInputType.phone,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(10),
                                ],
                                validator: (val) => Validate.validateMobileNumber(val),
                              ),
                              SizedBox(height: 2.h),
                              CommonTextField(
                                hintText: "Enter password",
                                headerText: 'Password',
                                isRed: true,
                                controller: controller.passwordController,
                                obscureText: true,
                                validator: (val) => validatePassword(val),
                              ),
                            ],
                            SizedBox(height: 2.h),
                            Obx(
                              () => controller.roles.isNotEmpty
                                  ? CommonDropdown<GetAllRole>(
                                      headerText: 'User Role',
                                      hintText: "Select User Role",
                                      items: controller.roles,
                                      validator: (val) {
                                        if (val == null) {
                                          return "Please select role";
                                        }
                                        return null;
                                      },
                                      selectedValue: controller.selectedRole!,
                                      itemLabel: (item) => item.roleName ?? '',
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            if (controller.isEdit.value) ...[
                              SizedBox(height: 2.h),
                              Text(
                                "Active Status",
                                style: MyTexts.medium15.copyWith(color: MyColors.gray2E),
                              ),
                              const Gap(8),
                              Obx(
                                () => SwitchListTile(
                                  title: Text(
                                    controller.isActive.value ? "Active" : "Inactive",
                                    style: MyTexts.medium14.copyWith(
                                      color: controller.isActive.value
                                          ? MyColors.primary
                                          : MyColors.red,
                                    ),
                                  ),
                                  value: controller.isActive.value,
                                  onChanged: (val) {
                                    controller.isActive.value = val;
                                  },
                                  activeColor: MyColors.primary,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ],

                            SizedBox(height: 2.h),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Obx(
              () => RoundedButton(
                buttonName: controller.isLoading.value
                    ? (controller.isEdit.value ? "Updating..." : "Adding...")
                    : (controller.isEdit.value ? "Update" : 'Add'),
                color: controller.isLoading.value ? MyColors.grayEA : null,
                onTap: controller.isLoading.value
                    ? null
                    : () {
                        if (!controller.formKey.currentState!.validate()) return;
                        if (controller.emailError.value.isNotEmpty) return;
                        controller.filedValidation();
                      },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
