import 'dart:ui';

import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpRole/controllers/sign_up_role_controller.dart';

class SignUpRoleView extends GetView<SignUpRoleController> {
  const SignUpRoleView({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: hideKeyboard,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            /// ✅ Background
            Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(Asset.loginBg),
                  fit: BoxFit.cover,
                ),
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.sw),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: _buildBackGround()),
                    ],
                  ),
                ),
              ),
            ),

            /// ✅ Blur overlay + Bottom Sheet
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: 0.15),
                  child: SafeArea(
                    child: Stack(
                      children: [
                      /// ✅ Skip Button
                      Positioned(
                        top: 20,
                        right: 20,
                        child: GestureDetector(
                          onTap: () => controller.skipNow(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "Skip Now",
                                  style: MyTexts.bold14.copyWith(color: const Color(0xFF1B2F62)),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 14,
                                  color: Color(0xFF1B2F62),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Material(
                          elevation: 10,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(24),
                            topRight: Radius.circular(24),
                          ),
                          shadowColor: Colors.black,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(24),
                                topRight: Radius.circular(24),
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                /// ✅ Handle bar
                                Container(
                                  width: 97,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade300,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),

                                const SizedBox(height: 12),

                                /// ✅ Title
                                Text(
                                  "Select Your Role",
                                  style: MyTexts.bold16.copyWith(
                                    color: Colors.black87,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                /// ✅ Subtitle
                                Text(
                                  "You can switch it later",
                                  style: MyTexts.regular13.copyWith(
                                    color: const Color(0xFF545454),
                                  ),
                                ),

                                const SizedBox(height: 20),

                                /// ✅ Role Cards
                                Obx(() => Row(
                                  children: [
                                    Expanded(
                                      child: _roleOptionButton(
                                        role: "partner",
                                        type: "Merchant",
                                        subtitle:
                                        "Sell construction materials & equipment.",
                                        icon: Asset.contractor,
                                        isSelected:
                                        controller.selectedFinalRole
                                            .value ==
                                            "partner",
                                        onTap: () {
                                          hideKeyboard();
                                          controller.selectedFinalRole.value =
                                          "partner";
                                          myPref.setRole(
                                            controller
                                                .selectedFinalRole.value,
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _roleOptionButton(
                                        role: "connector",
                                        type: "Connector",
                                        subtitle:
                                        "Buy materials & equipment for your projects.",
                                        icon: Asset.houseOwner,
                                        isSelected:
                                        controller.selectedFinalRole
                                            .value ==
                                            "connector",
                                        onTap: () {
                                          hideKeyboard();
                                          controller.selectedFinalRole.value =
                                          "connector";
                                          myPref.setRole(
                                            controller
                                                .selectedFinalRole.value,
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                )),

                                const SizedBox(height: 20),

                                /// ✅ Continue Button
                                Obx(() => GestureDetector(
                                  onTap: () {
                                    if (controller
                                        .selectedFinalRole.value.isEmpty) {
                                      return;
                                    }
                                      controller.openSignUpBottomSheet();
                                    // Get.to(
                                    //         () => SignUpMoreDetailsView());
                                  },
                                  child: Container(
                                    width: double.infinity,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      color: controller.selectedFinalRole
                                          .value.isEmpty
                                          ? Colors.grey.shade400
                                          : const Color(0xFF1B2F62),
                                      borderRadius:
                                      BorderRadius.circular(14),
                                    ),
                                    child: const Center(
                                      child: Text(
                                        "Continue",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                )),

                                const SizedBox(height: 12),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ],
        ),
      ),
    );
  }

  /// ✅ Role Option Button
  Widget _roleOptionButton({
    required String icon,
    required String role,
    required String type,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 203,
        width: 173.5,
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFB8F0E0), // ✅ green-teal
              Color(0xFFD4EEF9), // ✅ light blue
            ],
          )
              : LinearGradient(
            colors: [
              Colors.grey.shade100,
              Colors.grey.shade100,
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? Colors.teal.shade200
                : Colors.grey.shade200,
            width: 0.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// ✅ Image top
              Expanded(
                child: Center(
                  child: Image.asset(
                    icon,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              /// ✅ Title
              Center(
                child: Text(
                  type,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ),

              const SizedBox(height: 4),

              /// ✅ Subtitle
              Center(
                child: Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackGround() {
    return GridView.builder(
      itemCount: controller.roleImages.length,
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
      ),
      itemBuilder: (BuildContext context, int index) {
        return getItemList(controller.roleImages[index]);
      },
    );
  }

  Widget getItemList(String roleImagePath) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, right: 8),
      child: Container(
        width: 100,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: MyColors.gra54EA),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 90,
                    height: 90,
                    child: Image.asset(roleImagePath),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildRoleCard(int index, String imagePath, String roleName) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          controller.selectedFinalRole.value = "";
          controller.selectRole(controller.roleId[index]);
          if (controller.selectedRole.value == 1) {
            controller.selectedRoleName.value = "Merchant";
          } else if (controller.selectedRole.value == 6) {
            controller.selectedRoleName.value =
                controller.otherRoleController.text;
            return;
          } else {
            controller.selectedRoleName.value =
                controller.roleName[controller.selectedRole.value - 1];
          }
        },
        child: Padding(
          padding: const EdgeInsets.only(top: 8.0, right: 8),
          child: Container(
            decoration: BoxDecoration(
              color: index == 1 ? const Color(0xFFFFFDEA) : null,
              border: Border.all(
                color: controller.selectedRole.value - 1 == index
                    ? MyColors.primary
                    : MyColors.grayD4,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 90,
                            height: 90,
                            child: Image.asset(imagePath),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            roleName,
                            style: MyTexts.bold16,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (controller.selectedRole.value - 1 == index)
                  Align(
                    alignment: Alignment.topRight,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: MyColors.primary,
                        shape: BoxShape.circle,
                      ),
                      margin: const EdgeInsets.all(8),
                      padding: const EdgeInsets.all(4.0),
                      child: Icon(
                        Icons.done_rounded,
                        color: MyColors.white,
                        size: 16,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
