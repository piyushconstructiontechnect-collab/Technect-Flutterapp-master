import 'package:construction_technect/app/modules/MarketPlace/Partner/More/Profile/controllers/save_login_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

class SavedLoginDialog extends StatelessWidget {
  const SavedLoginDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SavedLoginController());

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 30),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// 🔹 Close Button
            Align(
              alignment: Alignment.topLeft,
              child: GestureDetector(
                onTap: () => Get.back(),
                child: const Icon(Icons.close, size: 22, color: Colors.black87),
              ),
            ),

            // const SizedBox(height: 12),

            /// 🔹 Cloud Border Circle
            Container(
              height: 60,
              width: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade300, width: 1.4),
              ),
              child: const Center(
                child: Icon(
                  Icons.cloud_upload_outlined,
                  size: 34,
                  color: Colors.black87,
                ),
              ),
            ),

            const SizedBox(height: 12),

            /// 🔹 Title + Custom Toggle
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Saved login",
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
                ),

                Obx(() {
                  return GestureDetector(
                    onTap: controller.toggle,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 52,
                      height: 28,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        color: controller.isSaved.value
                            ? const Color(0xFFF7EF9C)
                            : Colors.grey.shade300,
                      ),
                      child: AnimatedAlign(
                        duration: const Duration(milliseconds: 250),
                        alignment: controller.isSaved.value
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: 3,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),

            const SizedBox(height: 7),

            /// 🔹 Description
            const Text(
              "We’ll save the login info for your Construction Technect account to your device’s cloud backup. So you don't have to login next time",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Color(0xFF595959),
              ),
            ),

            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }
}
