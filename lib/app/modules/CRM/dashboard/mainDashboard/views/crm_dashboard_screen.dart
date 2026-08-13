import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/widgets/no_permission_widget.dart';
import 'package:construction_technect/app/modules/CRM/dashboard/mainDashboard/controller/crm_dashboard_controller.dart';
import 'package:construction_technect/app/modules/CRM/dashboard/mainDashboard/model/dashboard_model.dart';
import 'package:construction_technect/app/modules/CRM/dashboard/mainDashboard/views/widget/analysis_section_widget.dart';
import 'package:construction_technect/app/modules/CRM/dashboard/mainDashboard/views/widget/crm_header.dart';
import 'package:construction_technect/app/modules/CRM/dashboard/mainDashboard/views/widget/lead_conversation_section_widget.dart';
import 'package:construction_technect/app/modules/CRM/dashboard/mainDashboard/views/widget/product_chart_widget.dart';
import 'package:construction_technect/app/modules/CRM/dashboard/mainDashboard/views/phone_screen.dart';
import 'package:construction_technect/app/modules/CRM/dashboard/mainDashboard/views/widget/chat_page.dart';

class CRMDashboardScreen extends GetView<CRMDashboardController> {
  const CRMDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LoaderWrapper(
      isLoading: controller.isLoading,
      child: GestureDetector(
        onTap: hideKeyboard,
        child: Scaffold(
          body: Stack(
            children: [
              Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(image: AssetImage(Asset.categoryBg), fit: BoxFit.cover),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
                      child: CrmHeader(),
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () async {
                          await controller.refreshDashboard();
                        },
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Gap(8),
                              Container(
                                decoration: const BoxDecoration(color: Color(0xffffffac8)),
                                padding: const EdgeInsets.symmetric(horizontal: 24.0),

                                child: Obx(
                                  () => Column(
                                    children: [
                                      pillTabBar(
                                        tabs: const ['Product', 'Service', 'Fleet'],
                                        selectedTab: controller.selectedMainTab.value,
                                        onTabChanged: (tab) => controller.toggleMainTab(tab),
                                      ),
                                      const Gap(16),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          tabBar(
                                            onTap: () => controller.toggleMarketingSalesAccounts(
                                              "Marketing",
                                            ),
                                            icon: Asset.MM,
                                            name: 'Marketing',
                                            isMarketPlace:
                                                controller.selectedSubTab.value == "Marketing",
                                          ),
                                          tabBar(
                                            onTap: () =>
                                                controller.toggleMarketingSalesAccounts("Sales"),
                                            icon: Asset.bar_chart,
                                            name: 'Sales',
                                            isMarketPlace:
                                                controller.selectedSubTab.value == "Sales",
                                          ),
                                          tabBar(
                                            onTap: () =>
                                                controller.toggleMarketingSalesAccounts("Order"),
                                            icon: Asset.shopping,
                                            name: 'Order',
                                            isMarketPlace:
                                                controller.selectedSubTab.value == "Order",
                                          ),
                                          tabBar(
                                            onTap: () =>
                                                controller.toggleMarketingSalesAccounts("Accounts"),
                                            icon: Asset.users,
                                            name: 'Accounts',
                                            isMarketPlace:
                                                controller.selectedSubTab.value == "Accounts",
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(color: MyColors.white),
                                padding: const EdgeInsets.symmetric(horizontal: 2.0),
                                child: Obx(() {
                                  final tabs = [
                                    'Enquiry Received',
                                    'Lead Captured',
                                    'Lead Assigned',
                                    'Lead Contact',
                                    'Lead Qualified',
                                    'Lead RFQ',
                                    'Lead Quote',
                                    'Lead Deal',
                                  ];
                                  return SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    physics: const AlwaysScrollableScrollPhysics(),
                                    child: Row(
                                      children: List.generate(
                                        tabs.length,
                                        (index) => Padding(
                                          padding: const EdgeInsets.only(right: 8.0),
                                          child: secTabBar(
                                            onTap: () => controller.toggleSecondaryTab(tabs[index]),
                                            name: tabs[index],
                                            isMarketPlace:
                                                controller.selectedSecTab.value == tabs[index],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                              const Gap(4),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                child: Row(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(left: 16),
                                      child: statsCard(
                                        title: 'Total Enquiry',
                                        value: '123',
                                        subtitle: '',
                                        gradientColors: [
                                          const Color(0xFFD3F2EC),
                                          const Color(0xFFE9F8F5),
                                        ],
                                      ),
                                    ),
                                    const Gap(12),
                                    statsCard(
                                      title: 'Inbound Lead',
                                      value: '123%',
                                      subtitle: '',
                                      gradientColors: [
                                        const Color(0xFFE4F5E9),
                                        const Color(0xFFF1FAF4),
                                      ],
                                    ),
                                    const Gap(12),
                                    statsCard(
                                      title: 'Outbound Lead',
                                      value: '\$123',
                                      subtitle: '',
                                      gradientColors: [
                                        const Color(0xFFFCE8ED),
                                        const Color(0xFFFEF4F6),
                                      ],
                                    ),
                                    const Gap(12),
                                    statsCard(
                                      title: 'Referral Leads',
                                      value: '123',
                                      subtitle: '',
                                      gradientColors: [
                                        const Color(0xFFFEF1D3),
                                        const Color(0xFFFFFBF0),
                                      ],
                                    ),
                                    const Gap(16),
                                  ],
                                ),
                              ),

                              const Gap(16),

                              /// ✅ Filters Row
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    _buildFilterDropdown("All Sources"),
                                    _buildFilterDropdown("Monthly"),
                                  ],
                                ),
                              ),

                              const Gap(8),

                              /// ✅ Funnel and Source Distribution
                              Obx(() {
                                if (controller.selectedSecTab.value != 'Enquiry Received') {
                                  return const SizedBox.shrink();
                                }
                                return const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 8),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(flex: 5, child: FunnelChartWidget(funnelData: [])),
                                      Gap(16),
                                      Expanded(flex: 4, child: SourceDistributionWidget()),
                                    ],
                                  ),
                                );
                              }),

                              // const Gap(24),

                              /// ✅ Revenue Trend
                              // const Padding(
                              //   padding: EdgeInsets.symmetric(horizontal: 16),
                              //   child: RevenueTrendWidget(),
                              // ),
                              const Gap(16),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                child: Obx(() {
                                  if (!controller.canShowCurrentTab()) {
                                    return Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: MediaQuery.of(context).size.height / 4,
                                      ),
                                      child: const NoPermissionWidget(
                                        message: 'No permission for this section',
                                      ),
                                    );
                                  }

                                  return Column(
                                    children: [
                                      if (controller.selectedSecTab.value !=
                                          "Enquiry Received") ...[
                                        searchBar(
                                          controller: controller.searchController,
                                          onFilterTap: () => print('Filter tapped'),
                                          onAddTap: () => Get.toNamed(Routes.ADD_LEAD),
                                        ),
                                        const Gap(8),
                                      ],
                                      if (controller.selectedSecTab.value ==
                                          "Enquiry Received") ...[
                                        const Gap(4),
                                        Container(
                                          decoration: BoxDecoration(color: MyColors.white),
                                          padding: const EdgeInsets.symmetric(horizontal: 2.0),
                                          child: Obx(() {
                                            final tabs = ['All', 'Inbound', 'Outbound', 'Referral'];
                                            return SingleChildScrollView(
                                              scrollDirection: Axis.horizontal,
                                              physics: const AlwaysScrollableScrollPhysics(),
                                              child: Row(
                                                mainAxisSize: tabs.length > 3
                                                    ? MainAxisSize.min
                                                    : MainAxisSize.max,
                                                mainAxisAlignment: tabs.length > 3
                                                    ? MainAxisAlignment.start
                                                    : MainAxisAlignment.spaceEvenly,
                                                children: List.generate(
                                                  tabs.length,
                                                  (index) => Padding(
                                                    padding: const EdgeInsets.only(right: 8.0),
                                                    child: thirdTabBar(
                                                      onTap: () =>
                                                          controller.toggleThirdTab(tabs[index]),
                                                      name: tabs[index],
                                                      isSelected:
                                                          controller.selectedThirdTab.value ==
                                                          tabs[index],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          }),
                                        ),
                                        const Gap(1),
                                        Obx(
                                          () => ListView.builder(
                                            itemCount: controller.filteredLeads.length,
                                            shrinkWrap: true,
                                            physics: const NeverScrollableScrollPhysics(),
                                            itemBuilder: (context, index) {
                                              final lead = controller.filteredLeads[index];
                                              return leadCard(
                                                leadName: lead.customerName ?? 'Lead Name',
                                                leadId: lead.leadId,
                                                qtyUnit: 'Qty unit',
                                                feb: lead.createdAt.split('T')[0],
                                                location: lead.location ?? 'Unknown',
                                                distance: lead.distance ?? 'N/A',
                                                material: lead.moduleType,
                                                productName: lead.productName ?? 'No Product',
                                                priority: lead.priority,
                                                onMoreTap: () =>
                                                    showAssignSheet(context, leadId: lead.leadId),
                                              );
                                            },
                                          ),
                                        ),
                                      ] else ...[
                                        Container(
                                          decoration: BoxDecoration(color: MyColors.white),
                                          padding: const EdgeInsets.symmetric(horizontal: 2.0),
                                          child: Obx(() {
                                            final tabs =
                                                controller.selectedSecTab.value == "Lead Captured"
                                                ? ['All', 'Outbound', 'Referral', 'Return']
                                                : controller.selectedSecTab.value == "Lead Contact"
                                                ? ['All', 'Reached out', 'Pending']
                                                : controller.selectedSecTab.value ==
                                                      "Lead Qualified"
                                                ? ['All', 'Converted', 'Rejected']
                                                : controller.selectedSecTab.value == "Lead RFQ"
                                                ? ['All', 'Send', 'Pending']
                                                : controller.selectedSecTab.value == "Lead Deal"
                                                ? ['All', 'Won', 'Lost']
                                                : controller.selectedSecTab.value == "Lead Quote"
                                                ? ['All', 'Send', 'Pending']
                                                : ['All', 'Me', 'Team'];
                                            return SingleChildScrollView(
                                              scrollDirection: Axis.horizontal,
                                              physics: const AlwaysScrollableScrollPhysics(),
                                              child: Row(
                                                mainAxisSize: tabs.length > 3
                                                    ? MainAxisSize.min
                                                    : MainAxisSize.max,
                                                mainAxisAlignment: tabs.length > 3
                                                    ? MainAxisAlignment.start
                                                    : MainAxisAlignment.spaceEvenly,
                                                children: List.generate(
                                                  tabs.length,
                                                  (index) => Padding(
                                                    padding: const EdgeInsets.only(right: 8.0),
                                                    child: thirdTabBar(
                                                      onTap: () =>
                                                          controller.toggleThirdTab(tabs[index]),
                                                      name: tabs[index],
                                                      isSelected:
                                                          controller.selectedThirdTab.value ==
                                                          tabs[index],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          }),
                                        ),
                                        Obx(
                                          () => ListView.builder(
                                            itemCount: controller.filteredLeads.length,
                                            shrinkWrap: true,
                                            physics: const NeverScrollableScrollPhysics(),
                                            itemBuilder: (context, index) {
                                              final lead = controller.filteredLeads[index];
                                              return Dismissible(
                                                key: Key(lead.id),
                                                direction: DismissDirection.endToStart,
                                                background: Container(
                                                  alignment: Alignment.centerRight,
                                                  padding: EdgeInsets.only(right: 4.w),
                                                  color: Colors.green.shade400,
                                                  child: const Icon(
                                                    Icons.delete_outline_rounded,
                                                    color: Colors.white,
                                                    size: 24,
                                                  ),
                                                ),
                                                onDismissed: (direction) {
                                                  Get.rawSnackbar(
                                                    messageText: const Text(
                                                      "Lead deleted",
                                                      style: TextStyle(color: Colors.white),
                                                    ),
                                                    backgroundColor: Colors.black87,
                                                    borderRadius: 8,
                                                    margin: const EdgeInsets.all(16),
                                                  );
                                                },
                                                child: secLeadCard(
                                                  leadName: lead.customerName ?? 'Lead Name',
                                                  leadId: lead.leadId,
                                                  qtyUnit: 'Qty unit',
                                                  feb: lead.createdAt.split('T')[0],
                                                  location: lead.location ?? 'Unknown',
                                                  distance: lead.distance ?? 'N/A',
                                                  material: lead.moduleType,
                                                  productName: lead.productName ?? 'No Product',
                                                  priority: lead.priority,
                                                  assignedBy: 'Naman Kumar',
                                                  assignedByImage: Asset.profil,
                                                  assignedTo: 'Naman Kumar',
                                                  assignedToImage: Asset.profil,
                                                  onMoreTap: () {
                                                    showAssignSheet(context, leadId: lead.leadId);
                                                    print('More tapped for lead ${lead.leadId}');
                                                  },
                                                  onCallTap: () => print('Call tapped'),
                                                  onChatTap: () => print('Chat tapped'),
                                                  onNoteTap: () => print('Note tapped'),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ],
                                      const Gap(12),
                                      const Gap(24),
                                      const ProductChartWidget(),
                                      const Gap(24),
                                      if (controller.totalMarketing.value)
                                        Obx(
                                          () => ConversionRateChart(
                                            percentage: controller.conversionRate,
                                          ),
                                        )
                                      else if (controller.totalSales.value)
                                        Obx(
                                          () => RevenueSummaryWidget(
                                            revenueSummary: controller.revenueSummary,
                                          ),
                                        )
                                      else
                                        const SizedBox.shrink(),
                                      const Gap(24),
                                    ],
                                  );
                                }),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void showAssignSheet(BuildContext context, {required String leadId}) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Colors.white,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header line
              Container(
                height: 4,
                width: 60,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Gap(10),

              // Title
              Text('Assign', style: MyTexts.bold16.copyWith(color: Colors.black)),
              const Gap(14),

              // List of people
              SizedBox(
                height: 220,
                child: ListView.builder(
                  itemCount: 4,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final names = ['Myself', 'Name', 'Name', 'Name'];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: GestureDetector(
                        onTap: () {
                          final teammateName = names[index];
                          Navigator.pop(context); // Close Assign Sheet
                          showNoteSheet(leadId: leadId, teammateName: teammateName);
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Avatar and Name
                            Row(
                              children: [
                                // Avatar
                                const CircleAvatar(
                                  radius: 20,
                                  backgroundColor: Color(0xFF8B7355),
                                  backgroundImage: AssetImage(Asset.profil),
                                  child: Icon(Icons.person, color: Colors.white, size: 25),
                                ),
                                const Gap(14),

                                // Name and Designation
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      names[index],
                                      style: MyTexts.bold14.copyWith(
                                        color: Colors.black,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const Gap(4),
                                    Text(
                                      'Designation',
                                      style: MyTexts.regular12.copyWith(
                                        color: Colors.grey.shade600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),

                            // Select icon
                            Icon(Icons.link, color: Colors.grey.shade500, size: 22),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const Gap(16),

              // Divider
              // Divider(color: Colors.grey.shade300, height: 1),

              // const Gap(16),

              // Cancel Button
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      // decoration: BoxDecoration(
                      // border: Border.all(color: Colors.grey.shade400, width: 1.5),
                      //   borderRadius: BorderRadius.circular(4),
                      // ),
                      child: Row(
                        children: [
                          Icon(Icons.close, size: 16, color: Colors.grey.shade600),
                          const Gap(8),
                          Text(
                            'Cancel',
                            style: MyTexts.medium13.copyWith(
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget leadCard({
    required String leadName,
    required String leadId,
    required String qtyUnit,
    required String feb,
    required String location,
    required String distance,
    required String material,
    required String productName,
    required String priority,
    required void Function()? onMoreTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      decoration: BoxDecoration(
        border: const Border(left: BorderSide(color: MyColors.red, width: 2)),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(12),
          bottomLeft: Radius.circular(12),
        ),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(-2, 0),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with name and more button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: const Color(0xFFD4A574),
                      child: Text(leadName[0], style: MyTexts.bold16.copyWith(color: Colors.white)),
                    ),
                    const Gap(12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(leadName, style: MyTexts.bold14.copyWith(color: Colors.black)),
                        Text(
                          'Lead Id : $leadId',
                          style: MyTexts.regular12.copyWith(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: onMoreTap,
                  child: Icon(Icons.more_vert, color: Colors.grey.shade600),
                ),
              ],
            ),
            const Gap(6),
            const Divider(height: 5, color: Color(0xFFFFC107)),
            // Qty, Feb, Location, Distance
            Container(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 1),
              decoration: BoxDecoration(
                // color: Color(0xFFFFFAE6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Qty unit | 💔 $feb | 📍 $location | 📏 $distance',
                style: MyTexts.regular13.copyWith(color: Colors.black87),
              ),
            ),
            // const Gap(2),

            // Date, Time
            Text('Date , Time', style: MyTexts.regular14.copyWith(color: Colors.black87)),
            const Gap(4),

            // Material
            Row(
              children: [
                Text('Material', style: MyTexts.regular13.copyWith(color: Colors.black54)),
                const Gap(24),
                Text(productName, style: MyTexts.medium13.copyWith(color: const Color(0xFF4CAF50))),
              ],
            ),
            const Gap(4),

            // Priority Bar
            Row(
              children: [
                Text('Priority', style: MyTexts.regular13.copyWith(color: Colors.black54)),
                const Gap(24),
                Expanded(
                  child: Stack(
                    children: [
                      Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      Container(
                        height: 4,
                        width: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFC107),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Gap(6),

            // Bottom buttons
            Row(
              children: [
                // New Lead Button
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFF2196F3), width: 1.5),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.circle, size: 8, color: Color(0xFF2196F3)),
                      const Gap(6),
                      Text(
                        controller.selectedSecTab.value,
                        style: MyTexts.medium13.copyWith(color: const Color(0xFF2196F3)),
                      ),
                    ],
                  ),
                ),
                const Gap(8),

                // Inbound Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFF4CAF50), width: 1.5),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.circle, size: 8, color: Color(0xFF4CAF50)),
                      const Gap(6),
                      Text('Inbound', style: MyTexts.medium12.copyWith(color: const Color(0xFF4CAF50))),
                    ],
                  ),
                ),
                const Spacer(),

                GestureDetector(
                  // onTap: onCallTap,
                  child: _buildIconContainer(Icons.chat_bubble_outline),
                ),
                const Gap(12),
                GestureDetector(
                  // onTap: onChatTap,
                  child: _buildIconContainer(Icons.event_note_sharp),
                ),
                const Gap(12),
                GestureDetector(
                  // onTap: onNoteTap,
                  child: _buildIconContainer(Icons.link),
                ),
                // Icons at bottom right
                // Icon(Icons.chat_bubble, color: Colors.black87, size: 20),
                // const Gap(12),
                // GestureDetector(
                //   onTap: () => showNoteSheet(),
                //   child: Icon(
                //     Icons.speaker_notes_sharp,
                //     color: Colors.black87,
                //     size: 20,
                //   ),
                // ),
                // const Gap(12),
                // Icon(Icons.insert_link, color: Colors.black87, size: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget secLeadCard({
    required String leadName,
    required String leadId,
    required String qtyUnit,
    required String feb,
    required String location,
    required String distance,
    required String material,
    required String productName,
    required String priority,
    required String assignedBy,
    required String assignedByImage,
    required String assignedTo,
    required String assignedToImage,
    required void Function()? onMoreTap,
    required void Function()? onCallTap,
    required void Function()? onChatTap,
    required void Function()? onNoteTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
      decoration: BoxDecoration(
        border: const Border(left: BorderSide(color: MyColors.red, width: 2)),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(12),
          bottomLeft: Radius.circular(12),
        ),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(-2, 0),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with name and more button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: const Color(0xFFD4A574),
                      backgroundImage: AssetImage(assignedByImage),
                      child: Text(leadName[0], style: MyTexts.bold16.copyWith(color: Colors.white)),
                    ),
                    const Gap(12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(leadName, style: MyTexts.bold14.copyWith(color: Colors.black)),
                        Text(
                          'Lead Id : $leadId',
                          style: MyTexts.regular12.copyWith(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: onMoreTap,
                  child: Icon(Icons.more_vert, color: Colors.grey.shade600),
                ),
              ],
            ),
            const Gap(2),
            const Divider(height: 5, color: Color(0xFFFFC107)),

            // Qty, Feb, Location, Distance
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
              child: Text(
                'Qty unit | 💔 $feb | 📍 $location | 📏 $distance',
                style: MyTexts.regular13.copyWith(color: Colors.black87),
              ),
            ),
            const Gap(6),

            // Date, Time
            Text('Date , Time', style: MyTexts.regular14.copyWith(color: Colors.black87)),
            const Gap(8),

            // Material
            Row(
              children: [
                Text('Material', style: MyTexts.regular13.copyWith(color: Colors.black54)),
                const Gap(24),
                Text(productName, style: MyTexts.medium13.copyWith(color: const Color(0xFF4CAF50))),
              ],
            ),
            const Gap(8),

            // Priority Bar
            Row(
              children: [
                Text('Priority', style: MyTexts.regular13.copyWith(color: Colors.black54)),
                const Gap(24),
                Expanded(
                  child: Stack(
                    children: [
                      Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      Container(
                        height: 6,
                        width: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFC107),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Gap(16),

            // // Assigned By
            // Row(
            //   children: [
            //     Text('Assigned by', style: MyTexts.regular13.copyWith(color: Colors.black54)),
            //     const Gap(12),
            //     CircleAvatar(radius: 10, backgroundImage: AssetImage(assignedByImage)),
            //     const Gap(8),
            //     Text('@$assignedBy', style: MyTexts.regular12.copyWith(color: Colors.black87)),
            //   ],
            // ),
            // const Gap(8),
            //
            // // Assigned To
            // Row(
            //   children: [
            //     Text('Assigned To', style: MyTexts.regular13.copyWith(color: Colors.black54)),
            //     const Gap(12),
            //     CircleAvatar(radius: 10, backgroundImage: AssetImage(assignedToImage)),
            //     const Gap(8),
            //     Text('@$assignedTo', style: MyTexts.regular12.copyWith(color: Colors.black87)),
            //   ],
            // ),
            // const Gap(16),

            // Bottom buttons and icons
            Row(
              children: [
                // Stages Button
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFC5D9F9), width: 1.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFF304068)),
                        ),
                        child: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 12,
                          color: Color(0xFF304068),
                        ),
                      ),
                      const Gap(10),
                      Text(
                        'Stages',
                        style: MyTexts.medium16.copyWith(
                          color: const Color(0xFF304068),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),

                // Link Icon
                GestureDetector(
                  onTap: onMoreTap,
                  child: const Icon(Icons.link, color: Color(0xFF304068), size: 28),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconContainer(IconData icon) {
    return Container(
      width: 25,
      height: 25,
      decoration: BoxDecoration(
        color: Colors.white, // ✅ white bg
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300, // ✅ grey shadow
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Icon(
        icon,
        color: const Color(0xFF595959), // ✅ icon color
        size: 14,
      ),
    );
  }

  void showConfirmDialog({
    required String fullName,
    required String actionType, // 'call' or 'chat'
    required void Function()? onYesTap,
  }) {
    final icon = actionType == 'call' ? Icons.call_outlined : Icons.message;
    final actionText = actionType == 'call' ? 'call' : 'message';

    Get.dialog(
      Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon in center
              Icon(icon, color: MyColors.primary, size: 25),
              const Gap(20),

              // Question text
              Text(
                'Are you sure you want to $actionText $fullName ?',
                style: MyTexts.medium16.copyWith(color: Colors.black),
                textAlign: TextAlign.center,
              ),
              // const Gap(4),
              // Text(
              //   fullName,
              //   style: MyTexts.bold16.copyWith(
              //     color: MyColors.primary,
              //     fontWeight: FontWeight.w700,
              //   ),
              //   textAlign: TextAlign.center,
              // ),
              // const Gap(4),
              // Text(
              //   '?',
              //   style: MyTexts.medium16.copyWith(color: Colors.black),
              // ),
              const Gap(24),

              // Buttons
              Row(
                children: [
                  // No Button (filled with primary color)

                  // Yes Button (border only)
                  Expanded(
                    child: GestureDetector(
                      onTap: onYesTap,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: MyColors.primary, width: 1.5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            'Yes',
                            style: MyTexts.bold14.copyWith(
                              color: MyColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Gap(12),

                  Expanded(
                    child: GestureDetector(
                      onTap: () => Get.back(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: MyColors.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            'No',
                            style: MyTexts.bold14.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget searchBar({
    required TextEditingController controller,
    required void Function()? onFilterTap,
    required void Function()? onAddTap,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      child: Row(
        children: [
          // Search Field
          Expanded(
            child: Container(
              height: 30,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300, width: 1.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: 'Search for',
                  hintStyle: MyTexts.regular14.copyWith(color: Colors.grey.shade400),
                  prefixIcon: Icon(Icons.search, color: Colors.grey.shade400, size: 18),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),
          ),
          const Gap(12),

          // Filter Button
          GestureDetector(
            onTap: onFilterTap,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300, width: 0.5),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Icon(Icons.tune, color: Colors.grey.shade600, size: 20),
            ),
          ),
          const Gap(10),

          // Add Button
          GestureDetector(
            onTap: onAddTap,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300, width: 0.5),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Icon(Icons.add, color: Colors.grey.shade600, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget statsCard({
    required String title,
    required String value,
    required String subtitle,
    required List<Color> gradientColors,
  }) {
    return Container(
      width: 130, // Increased width for better text spacing
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors.map((c) => c.withOpacity(0.9)).toList(),
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: MyTexts.medium12.copyWith(
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                child: const Icon(Icons.north_east_rounded, size: 10, color: Colors.white),
              ),
            ],
          ),
          const Gap(12),
          Text(value, style: MyTexts.bold20.copyWith(color: Colors.black, letterSpacing: -0.5)),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Text(label, style: MyTexts.medium13),
          const SizedBox(width: 8),
          Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: Colors.grey.shade600),
        ],
      ),
    );
  }
}

class TotalCount extends StatelessWidget {
  final String title;
  final String count;
  final String percentage;
  final void Function()? onTap;

  const TotalCount({
    super.key,
    required this.title,
    required this.count,
    required this.percentage,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: MyColors.grayD4),
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        width: double.infinity,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: MyTexts.medium18),
                  const Gap(11),
                  Text(count, style: MyTexts.medium18),
                  const Gap(11),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE1FFD4),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      percentage,
                      style: MyTexts.bold16.copyWith(color: const Color(0xFF4FB523)),
                    ),
                  ),
                ],
              ),
            ),
            SvgPicture.asset(Asset.chartGreen),
            const Gap(20),
          ],
        ),
      ),
    );
  }
}

Widget pillTabBar({
  required List<String> tabs,
  required String selectedTab,
  required Function(String) onTabChanged,
}) {
  return Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(50),
      border: Border.all(color: Colors.grey.shade200), // Added for visibility against white bg
    ),
    child: Row(
      children: tabs.map((tab) {
        final bool isSelected = selectedTab == tab;
        return Expanded(
          child: GestureDetector(
            onTap: () => onTabChanged(tab),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(50),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : [],
              ),
              child: Center(
                child: Text(
                  tab,
                  style: MyTexts.medium15.copyWith(
                    color: Colors.black87,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    ),
  );
}

Widget tabBar({
  required String icon,
  required String name,
  required bool isMarketPlace,
  required void Function()? onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: isMarketPlace ? Colors.white : Colors.transparent,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: Column(
        children: [
          SvgPicture.asset(
            icon,
            height: 24,
            width: 24,
            colorFilter: ColorFilter.mode(
              isMarketPlace ? MyColors.primary : Colors.grey,
              BlendMode.srcIn,
            ),
          ),
          const Gap(8),
          Text(
            name,
            style: isMarketPlace
                ? MyTexts.medium14.copyWith(color: MyColors.primary)
                : MyTexts.medium14,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

Widget secTabBar({
  required String name,
  required bool isMarketPlace,
  required void Function()? onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: const BoxDecoration(
        // color: isMarketPlace ? Colors.white : Colors.transparent,
        // borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: Column(
        children: [
          Text(
            name,
            style: isMarketPlace
                ? MyTexts.medium14.copyWith(color: MyColors.primary)
                : MyTexts.medium14,
            textAlign: TextAlign.center,
          ),
          const Gap(5),
          if (isMarketPlace)
            AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              height: 3,
              width: 73,
              decoration: const BoxDecoration(
                color: MyColors.primary,
                borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
              ),
            )
          else
            const SizedBox(height: 3, width: 73),
        ],
      ),
    ),
  );
}

Widget thirdTabBar({
  required String name,
  required bool isSelected,
  required void Function()? onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: const BoxDecoration(),
      child: Column(
        children: [
          Text(
            name,
            style: isSelected
                ? MyTexts.medium14.copyWith(color: MyColors.primary)
                : MyTexts.medium14,
            textAlign: TextAlign.center,
          ),
          const Gap(5),
          if (isSelected)
            AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              height: 3,
              width: 73,
              decoration: const BoxDecoration(
                color: MyColors.primary,
                borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
              ),
            )
          else
            const SizedBox(height: 3, width: 73),
        ],
      ),
    ),
  );
}

class RevenueSummaryWidget extends StatelessWidget {
  final RevenueSummary? revenueSummary;

  const RevenueSummaryWidget({super.key, this.revenueSummary});

  String _formatCurrency(int amount) {
    if (amount >= 100000) {
      return "${(amount / 100000).toStringAsFixed(2)}L";
    } else if (amount >= 1000) {
      return "${(amount / 1000).toStringAsFixed(0)}K";
    }
    return amount.toString();
  }

  @override
  Widget build(BuildContext context) {
    final summary = revenueSummary;
    return Container(
      padding: const EdgeInsets.all(20),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Revenue Summary", style: MyTexts.bold20),
          const Gap(15),
          Text(
            "Total Revenue : ₹ ${summary != null ? _formatCurrency(summary.totalRevenue) : "12,50,000"}",
            style: MyTexts.medium14,
            textAlign: TextAlign.start,
          ),
          const Gap(15),
          Text(
            "This Month      : ₹ ${summary != null ? _formatCurrency(summary.thisMonth) : "50,000"}",
            style: MyTexts.medium14,
          ),
          const Gap(15),
          Text(
            "Pending Payments : ₹ ${summary != null ? _formatCurrency(summary.pendingPayments) : "45,000"}",
            style: MyTexts.medium14,
          ),
          const Gap(15),
          Text(
            "Closed Deals  : ${summary != null ? summary.closedDeals.toString() : "45"}",
            style: MyTexts.medium14,
          ),
        ],
      ),
    );
  }
}

void showNoteSheet({required String leadId, required String teammateName}) {
  final controller = Get.find<CRMDashboardController>();
  final titleController = TextEditingController();
  final noteController = TextEditingController();

  Get.bottomSheet(
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header line
          Container(
            height: 4,
            width: 60,
            decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Gap(10),

          // Header with title
          Row(
            children: [
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 15.0),
                    child: Text(
                      'Note',
                      style: MyTexts.bold16.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pop(Get.overlayContext!);
                },
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400, width: 1.5),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(Icons.close, size: 16, color: Colors.grey.shade600),
                ),
              ),
            ],
          ),
          const Gap(20),

          // Title input
          TextField(
            controller: titleController,
            decoration: InputDecoration(
              hintText: 'Title',
              hintStyle: MyTexts.medium14.copyWith(
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w500,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              isDense: true,
            ),
            style: MyTexts.bold14.copyWith(color: Colors.black, fontWeight: FontWeight.w600),
          ),
          const Gap(12),

          // Note input with left border only
          Container(
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: Colors.grey.shade400, width: 4)),
            ),
            padding: const EdgeInsets.only(left: 12),
            child: TextField(
              controller: noteController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Take a Note',
                hintStyle: MyTexts.regular13.copyWith(color: Colors.grey.shade400),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
              style: MyTexts.regular13.copyWith(color: Colors.black87),
            ),
          ),
          const Gap(20),

          // Bottom icons
          Row(
            children: [
              // Attach icons
              GestureDetector(
                onTap: () => print('Edit tapped'),
                child: Icon(Icons.edit, size: 18, color: Colors.grey.shade500),
              ),
              const Gap(16),
              GestureDetector(
                onTap: () => print('Pin tapped'),
                child: Icon(Icons.push_pin_outlined, size: 18, color: Colors.grey.shade500),
              ),
              const Gap(16),
              GestureDetector(
                onTap: () => print('Upload tapped'),
                child: Icon(Icons.file_upload_outlined, size: 18, color: Colors.grey.shade500),
              ),

              const Spacer(),

              // Save Button
              GestureDetector(
                onTap: () async {
                  // Close Note Sheet
                  Navigator.pop(Get.overlayContext!);
                  await controller.assignLead(leadId, teammateName);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  decoration: BoxDecoration(
                    color: MyColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('Save', style: MyTexts.bold14.copyWith(color: Colors.white)),
                ),
              ),
            ],
          ),
          const Gap(20),
        ],
      ),
    ),
    isScrollControlled: true,
  );
}
