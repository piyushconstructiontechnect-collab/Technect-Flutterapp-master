import 'package:construction_technect/app/modules/MarketPlace/Partner/More/Profile/controllers/email_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

class RecentEmailsScreen extends StatelessWidget {
  const RecentEmailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(EmailController());

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            /// HEADER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap:(){
                      Navigator.pop(context);
      },
                      child: _circleIcon(Icons.arrow_back)),
                  const Spacer(),
                  const Text(
                    "Recent emails",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  // _circleIcon(Icons.more_vert),
                ],
              ),
            ),

            const Divider(height: 1),

            /// SEARCH BAR
            // Padding(
            //   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            //   child: Container(
            //     height: 42,
            //     padding: const EdgeInsets.symmetric(horizontal: 12),
            //     decoration: BoxDecoration(
            //       color: Colors.white,
            //       borderRadius: BorderRadius.circular(8),
            //       border: Border.all(color: Colors.grey.shade300),
            //     ),
            //     child: const Row(
            //       children: [
            //         Icon(Icons.search, size: 18, color: Color(0xFF595959)),
            //         SizedBox(width: 8),
            //         Expanded(
            //           child: Text(
            //             "Search for",
            //             style: TextStyle(
            //               fontSize: 13,
            //               color: Color(0xFF595959),
            //             ),
            //           ),
            //         ),
            //         Icon(Icons.mic, size: 18, color: Color(0xFF595959)),
            //       ],
            //     ),
            //   ),
            // ),

            /// LIST OR EMPTY
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.groupedEmails.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 30),
                      child: Text(
                        "Looks like you haven't received any emails from our side",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF595959),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: controller.groupedEmails.entries.map((entry) {
                    final month = entry.key;
                    final activities = entry.value;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// MONTH TITLE
                        Padding(
                          padding: const EdgeInsets.only(top: 12, bottom: 10),
                          child: Text(
                            month,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF595959),
                            ),
                          ),
                        ),

                        /// EMAIL ITEMS
                        ...activities.map(
                          (activity) => _emailItem(
                            title: activity.subject ?? "",
                            desc: activity.description ?? "",
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  /// EMAIL ITEM
  static Widget _emailItem({required String title, required String desc}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF7EF9C))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF595959),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(
            height: 32,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF243B6B)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              onPressed: () {},
              child: const Text(
                "Review",
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF243B6B),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _circleIcon(IconData icon) {
    return Container(
      height: 36,
      width: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Icon(icon, size: 18),
    );
  }
}
