import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/CRM/dashboard/mainDashboard/views/widget/chat_page.dart';

class ChatScreen extends StatefulWidget {
  final String fullName;

  const ChatScreen({required this.fullName});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  int _selectedTab = 0; // Track selected tab

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        title: Text(
          'Collab Hub',
          style: MyTexts.bold16.copyWith(color: Colors.black),
        ),
        centerTitle: true,
        actions: [
          GestureDetector(
            onTap: () => print('More options'),
            child: const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Icon(Icons.more_vert, color: Colors.black),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Tab Bar
          const Gap(5),
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(24),
            ),
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            // padding: const EdgeInsets.symmetric(vertical: 1, horizontal: 1),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [_buildTab('Connectors', 0), _buildTab('Team', 1)],
            ),
          ),

          // Chat List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              itemCount: 4,
              itemBuilder: (context, index) {
                final names = [
                  'Full Name',
                  'Full Name',
                  'Full Name',
                  'Full Name',
                ];
                final times = [
                  '2 hr',
                  '2 hr',
                  '22nd Jan 2026',
                  '22nd Jan 2026',
                ];
                final isOnline = index < 2;

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(),
                      child: GestureDetector(
                        onTap: () {
                          Get.put(ChatController()); // ✅ pehle put karo
                          Get.to(
                                () =>  const ChatPage(),
                            arguments: {
                              "name": names[index],
                              "isOnline": isOnline,
                            },
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(0),
                          ),
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              // Avatar with online indicator
                              Stack(
                                children: [
                                  CircleAvatar(
                                    radius: 24,
                                    backgroundColor: const Color(0xFFD4A574),
                                    child: Text(
                                      names[index][0],
                                      style: MyTexts.bold14.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  if (isOnline)
                                    Positioned(
                                      right: 0,
                                      bottom: 0,
                                      child: Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF4CAF50),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const Gap(12),

                              // Name and message
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          names[index],
                                          style: MyTexts.bold13.copyWith(
                                            color: Colors.black,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const Gap(4),
                                        const Icon(
                                          Icons.verified,
                                          size: 14,
                                          color: Color(0xFF2196F3),
                                        ),
                                      ],
                                    ),
                                    const Gap(4),
                                    Text(
                                      'Message sent preview',
                                      style: MyTexts.regular13.copyWith(
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Time
                              Text(
                                times[index],
                                style: MyTexts.regular13.copyWith(
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    /// ✅ Bottom Divider
                    const Divider(
                      color: Color(0xFFFFFAC8), // ✅
                      height: 1,
                      thickness: 1,
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String label, int tabIndex) {
    final bool isActive = _selectedTab == tabIndex;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = tabIndex;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 1, horizontal: 20),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.transparent, // ✅ active white
          borderRadius: BorderRadius.circular(24),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Center(
          child: Text(
            label,
            style: MyTexts.medium13.copyWith(
              color: isActive
                  ? MyColors
                        .primary // ✅ active — primary color
                  : Colors.grey.shade500,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
