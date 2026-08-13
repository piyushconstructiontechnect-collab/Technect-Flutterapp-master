import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/QuickAccess/settings/controller/setting_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/QuickAccess/settings/model/logged_in_device_model.dart';

class LoggedInScreen extends GetView<SettingController> {
  const LoggedInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchSessions();
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      body: SafeArea(
        child: Column(
          children: [
            /// ================= HEADER =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  /// Back Button
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Container(
                      height: 36,
                      width: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: const Icon(Icons.arrow_back, size: 18),
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    "Where you're logged in",
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  const SizedBox(width: 36), // Balanced spacer
                ],
              ),
            ),
            const Divider(height: 1),

            /// ================= LIST =================
            Expanded(
              child: Obx(() {
                if (controller.isSessionsLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.sessionsList.isEmpty) {
                  return const Center(
                    child: Text(
                      "No active sessions found",
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.sessionsList.length,
                  itemBuilder: (context, index) {
                    final session = controller.sessionsList[index];
                    return _deviceItem(session);
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  /// ================= DEVICE ITEM =================
  Widget _deviceItem(SessionData session) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFEAEAEA)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Icon based on device type
          Icon(
            session.deviceType?.toLowerCase() == 'web' ? Icons.laptop : Icons.smartphone,
            color: MyColors.primary,
            size: 24,
          ),
          const SizedBox(width: 12),

          /// Left Side Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${session.deviceName ?? 'Unknown Device'}${session.isCurrentDevice == true ? ' (Current)' : ''}",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Logged in at ${session.loginTime ?? 'Unknown time'} | ${session.location ?? 'Unknown location'}",
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: Color(0xFF595959),
                  ),
                ),
                if (session.ipAddress != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      "IP: ${session.ipAddress}",
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          /// Review Button
          if (session.isCurrentDevice != true)
            SizedBox(
              height: 32,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: MyColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                onPressed: () {
                  Get.dialog(DeviceDialog(session: session));
                },
                child: const Text(
                  "Review",
                  style: TextStyle(
                    fontSize: 12,
                    color: MyColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
class DeviceDialog extends GetView<SettingController> {
  final SessionData session;
  const DeviceDialog({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// Close Icon
            Align(
              alignment: Alignment.topLeft,
              child: GestureDetector(
                onTap: () => Get.back(),
                child: const Icon(Icons.close, size: 20),
              ),
            ),

            const SizedBox(height: 8),

            /// Title
            Text(
              session.deviceName ?? "Unknown Device",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 12),

            /// Description
            Text(
              "Logged in at ${session.loginTime ?? 'Unknown time'}\n"
              "${session.location ?? 'Unknown location'}",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),

            const SizedBox(height: 20),

            /// Buttons Row
            Row(
              children: [
                /// Logout Button
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: MyColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      Get.back();
                      if (session.id != null) {
                        controller.removeSession(session.id!);
                      }
                    },
                    child: const Text(
                      "Log Out",
                      style: TextStyle(
                        color: MyColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                /// Keep Button
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MyColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      Get.back();
                    },
                    child: const Text(
                      "Keep",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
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
}
