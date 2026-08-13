import 'package:construction_technect/app/core/utils/imports.dart';

class ChatPage extends GetView<ChatController> {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.black, size: 18),
          onPressed: () => Get.back(),
        ),
        title: Row(children: [
            /// ✅ Avatar + Online
            Stack(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.grey.shade200,
                  backgroundImage: const NetworkImage(
                    "https://img.freepik.com/free-photo/construction-site-sunset_23-2152006125.jpg",
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4CAF50),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(width: 2.w),

            /// ✅ Name + Online
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      "Full Name",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(width: 1.w),
                    const Icon(Icons.verified,
                        size: 14, color: Color(0xFF2196F3)),
                  ],
                ),
                const Text(
                  "Online",
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF4CAF50),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.phone_outlined,
                color: Colors.black, size: 22),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.more_vert,
                color: Colors.black, size: 22),
            onPressed: () {},
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(
            color: Color(0xFFFFFAC8),
            height: 1,
            thickness: 1,
          ),
        ),
      ),

      body: Column(
        children: [
          /// ✅ Messages List
          Expanded(
            child: Obx(() => ListView.builder(
              controller: controller.scrollController,
              padding: EdgeInsets.symmetric(
                  horizontal: 4.w, vertical: 2.h),
              itemCount: controller.messages.length,
              itemBuilder: (context, index) {
                final message = controller.messages[index];
                final bool isMe = message.isMe;
                final bool showDate = index == 0 ||
                    controller.messages[index - 1].date !=
                        message.date;

                return Column(
                  children: [
                    /// ✅ Date Header
                    if (showDate)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 1.h),
                        child: Text(
                          message.date,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade400,
                          ),
                        ),
                      ),

                    /// ✅ Message Bubble
                    Padding(
                      padding: EdgeInsets.only(bottom: 2.h),
                      child: Row(
                        mainAxisAlignment: isMe
                            ? MainAxisAlignment.end
                            : MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          /// ✅ Receiver Avatar
                          if (!isMe) ...[
                            const CircleAvatar(
                              radius: 16,
                              backgroundImage: NetworkImage(
                                "https://img.freepik.com/free-photo/construction-site-sunset_23-2152006125.jpg",

                              ),
                            ),
                            SizedBox(width: 2.w),
                          ],

                          /// ✅ Bubble
                          Container(
                            width: 197,
                            constraints: const BoxConstraints(
                              minHeight: 48, // ✅ minimum height
                            ),
                            decoration: BoxDecoration(
                              color: isMe
                                  ? const Color(0xFFFFFDEB) // ✅ outgoing — yellow
                                  : const Color(0xFFF4F7FF), // ✅ incoming — blue-white
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(5),     // ✅ figma
                                topRight: Radius.circular(15),   // ✅ figma
                                bottomRight: Radius.circular(5), // ✅ figma
                                bottomLeft: Radius.circular(15), // ✅ figma
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisSize: MainAxisSize.min, // ✅ auto increment
                              children: [
                                /// ✅ Message Text
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    message.text,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.black87,
                                      height: 1.5,
                                    ),
                                    softWrap: true,
                                    overflow: TextOverflow.visible,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                /// ✅ Time + Tick
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    if (isMe)
                                      Icon(
                                        Icons.done_all_rounded,
                                        size: 14,
                                        color: Colors.blue.shade300,
                                      ),
                                    if (isMe) const SizedBox(width: 4),
                                    Text(
                                      message.time,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          /// ✅ Sender Avatar
                          if (isMe) ...[
                            SizedBox(width: 2.w),
                            const CircleAvatar(
                              radius: 16,
                              backgroundImage: NetworkImage(
                                  "https://img.freepik.com/free-photo/construction-site-sunset_23-2152006125.jpg",
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                );
              },
            )),
          ),

          /// ✅ Bottom Input
          Obx(() => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// ✅ Input Row
              Padding(
                padding:  EdgeInsets.symmetric(vertical: controller.showAttachmentOptions.value?4:12, horizontal: 8),
                child: Row(
                  children: [
                    /// ✅ TextField Container
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F7FF),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: controller.messageController,
                                decoration: InputDecoration(
                                  hintText: "Type a message...",
                                  hintStyle: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade400,
                                  ),
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 15,
                                  ),
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {},
                              child: const Padding(
                                padding: EdgeInsets.only(right: 8),
                                child: Icon(
                                  Icons.mic_none_rounded,
                                  color: Color(0xFF1B2F62),
                                  size: 22,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(width: 2.w),

                    /// ✅ Attachment Button
                    GestureDetector(
                      onTap: () {
                        controller.showAttachmentOptions.value =
                        !controller.showAttachmentOptions.value; // ✅
                      },
                      child: Container(
                        width: 12.w,
                        height: 12.w,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF4F7FF),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.attach_file_rounded,
                          color: MyColors.primary,
                          size: 20,
                        ),
                      ),
                    ),

                    SizedBox(width: 2.w),

                    /// ✅ Send Button
                    GestureDetector(
                      onTap: controller.sendMessage,
                      child: Container(
                        width: 12.w,
                        height: 12.w,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF4F7FF),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.send_rounded,
                          color: MyColors.primary,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              /// ✅ Attachment Icons
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                height: controller.showAttachmentOptions.value ? 60 : 0,
                child: controller.showAttachmentOptions.value
                    ? Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _buildAttachIcon(Icons.location_on_outlined, () {}),
                      SizedBox(width: 4.w),
                      _buildAttachIcon(Icons.insert_drive_file_outlined, () {}),
                      SizedBox(width: 4.w),
                      _buildAttachIcon(Icons.videocam_outlined, () {}),
                      SizedBox(width: 4.w),
                      _buildAttachIcon(Icons.camera_alt_outlined, () {}),
                    ],
                  ),
                )
                    : const SizedBox.shrink(),
              ),
            ],
          )),

        ],
      ),
    );
  }
  Widget _buildAttachIcon(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: Color(0xFFF4F7FF), // ✅ icon ka bg color
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        child: Icon(
          icon,
          color: const Color(0xFF1B2F62),
          size: 22,
        ),
      ),
    );
  }
}

// ============================================================
// MODEL
// ============================================================
class ChatMessage {
  final String text;
  final String time;
  final String date;
  final bool isMe;

  ChatMessage({
    required this.text,
    required this.time,
    required this.date,
    required this.isMe,
  });
}

// ============================================================
// CONTROLLER
// ============================================================
class ChatController extends GetxController {
  final scrollController = ScrollController();
  final messageController = TextEditingController();
  RxBool showAttachmentOptions = false.obs;

  final RxList<ChatMessage> messages = <ChatMessage>[].obs;

  @override
  void onInit() {
    super.onInit();
    // ✅ Static data
    messages.addAll([
      ChatMessage(
        text: "Message",
        time: "2:51 PM",
        date: "22nd Jan 2026",
        isMe: false,
      ),
      ChatMessage(
        text: "Message",
        time: "2:01 PM",
        date: "22nd Jan 2026",
        isMe: true,
      ),
      ChatMessage(
        text: "Message",
        time: "2:11 PM",
        date: "22nd Jan 2026",
        isMe: false,
      ),
      ChatMessage(
        text: "Message",
        time: "2:01 PM",
        date: "22nd Jan 2026",
        isMe: true,
      ),
    ]);
  }

  void sendMessage() {
    if (messageController.text.trim().isEmpty) return;
    messages.add(ChatMessage(
      text: messageController.text.trim(),
      time: "Now",
      date: "22nd Jan 2026",
      isMe: true,
    ));
    messageController.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void onClose() {
    scrollController.dispose();
    messageController.dispose();
    super.onClose();
  }
}