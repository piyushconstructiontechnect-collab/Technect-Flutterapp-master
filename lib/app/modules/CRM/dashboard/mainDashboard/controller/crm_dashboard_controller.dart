import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/CRM/dashboard/mainDashboard/model/dashboard_model.dart';
import 'package:construction_technect/app/modules/CRM/dashboard/mainDashboard/model/leads_model.dart';
import 'package:construction_technect/app/modules/CRM/dashboard/mainDashboard/services/crm_dashboard_service.dart';

class CRMDashboardController extends GetxController {
  final CRMDashboardService _dashboardService = CRMDashboardService();
  final isLoading = false.obs;
  final isMock = true.obs; // Toggle this for testing vs production API
  TextEditingController searchController = TextEditingController();

  final allDashboardData = Rxn<AllDashboardData>();

  final selectedMainTab = 'Product'.obs;
  final selectedSubTab = 'Marketing'.obs;
  final leads = <Lead>[].obs;

  final leadMessages = [].obs;
  final leadsSummary = Rxn<dynamic>();

  List<Lead> get filteredLeads {
    // Filter by Secondary Tab (Status)
    final List<Lead> statusFiltered = leads.where((l) {
      if (selectedSecTab.value == 'Enquiry Received') {
        return l.status == 'Enquiry Received';
      } else if (selectedSecTab.value == 'Lead Captured') {
        return l.status == 'Lead Captured';
      } else if (selectedSecTab.value == 'Lead Assigned') {
        return l.status == 'Lead Assigned';
      } else if (selectedSecTab.value == 'Lead Contact') {
        return l.status == 'Lead Contact';
      } else if (selectedSecTab.value == 'Lead Qualified') {
        return l.status == 'Lead Qualified';
      } else if (selectedSecTab.value == 'Lead RFQ') {
        return l.status == 'Lead RFQ';
      } else if (selectedSecTab.value == 'Lead Quote') {
        return l.status == 'Lead Quote';
      } else if (selectedSecTab.value == 'Lead Deal') {
        return l.status == 'Lead Deal';
      }
      return false;
    }).toList();

    // Filter by Third Tab (Source) if in 'Enquiry Received' or 'Lead Captured'
    if ((selectedSecTab.value == 'Enquiry Received' || selectedSecTab.value == 'Lead Captured') &&
        selectedThirdTab.value != 'All') {
      return statusFiltered
          .where((l) => l.source.toLowerCase() == selectedThirdTab.value.toLowerCase())
          .toList();
    }

    return statusFiltered;
  }

  DashboardData? get currentDashboardData {
    if (allDashboardData.value == null) return null;

    // Using sub-tabs for data selection if Product/Service/Fleet is active
    if (selectedSubTab.value == 'Marketing') {
      return allDashboardData.value!.marketing;
    } else if (selectedSubTab.value == 'Sales') {
      return allDashboardData.value!.sales;
    } else {
      return allDashboardData.value!.account;
    }
  }

  double get conversionRate {
    final data = allDashboardData.value?.marketing;
    return data?.conversionRate ?? 78.0;
  }

  RevenueSummary? get revenueSummary {
    final data = allDashboardData.value?.sales;
    return data?.revenueSummary;
  }

  TotalCount? get totalDue {
    final data = allDashboardData.value?.account;
    return data?.totalDue;
  }

  final selectedFilterIndex = 0.obs;
  final filterTabs = [
    'Leads',
    'Contacted',
    'Qualified',
    'Requirement',
    'Quote sent',
    'Negotiation',
  ];

  final isCRMSelected = true.obs;

  final totalMarketing = true.obs;
  final totalSales = false.obs;
  final totalAccounts = false.obs;

  final rawLeads = 2.obs;
  final followUpLeads = 9.obs;
  final pendingLeads = 4.obs;
  final rawLeadsText = "Raw Leads".obs;
  final followUpLeadsText = "Follow up Leads".obs;
  final pendingLeadsText = "Pending Leads".obs;

  final funnelData = [
    {'label': 'Lead Generated', 'count': 45, 'color': const Color(0xFFEF4444)},
    {'label': 'Contacted', 'count': 30, 'color': const Color(0xFFF97316)},
    {'label': 'Requirement', 'count': 15, 'color': const Color(0xFF22C55E)},
    {'label': 'Quote Sent', 'count': 23, 'color': const Color(0xFF3B82F6)},
    {'label': 'Negotiation', 'count': 14, 'color': const Color(0xFFEAB308)},
    {'label': 'Follow up', 'count': 15, 'color': const Color(0xFF06B6D4)},
    {'label': 'Deal Won', 'count': 20, 'color': const Color(0xFF10B981)},
    {'label': 'Deal Lost', 'count': 5, 'color': const Color(0xFF6366F1)},
  ].obs;

  final leadConversations = [
    {'location': 'Rp nagar', 'product': 'Manufacture sand', 'id': '47'},
    {'location': 'Xp nagar', 'product': 'Manufacture sand', 'id': '48'},
    {'location': 'Jp nagar', 'product': 'Manufacture sand', 'id': '49'},
  ].obs;

  final chatNotificationCount = 2.obs;
  final alertNotificationCount = 2.obs;
  final bellNotificationCount = 2.obs;

  void onFilterTabChanged(int index) {
    selectedFilterIndex.value = index;

    if (filterTabs[index] == 'Requirement') {
      Get.toNamed(Routes.Add_New_REQUIREMENT);
    }
  }

  void leadSectionWidget() {
    final data = currentDashboardData;

    if (data != null && data.statCards.isNotEmpty) {
      // Use API data
      rawLeads.value = data.statCards[0].value;
      rawLeadsText.value = data.statCards[0].title;

      if (data.statCards.length > 1) {
        followUpLeads.value = data.statCards[1].value;
        followUpLeadsText.value = data.statCards[1].title;
      }

      if (data.statCards.length > 2) {
        pendingLeads.value = data.statCards[2].value;
        pendingLeadsText.value = data.statCards[2].title;
      }
    } else {
      // Fallback to hardcoded values
      if (totalMarketing.value) {
        rawLeads.value = 2;
        followUpLeads.value = 9;
        pendingLeads.value = 4;
        rawLeadsText.value = "Raw Leads";
        followUpLeadsText.value = "Follow up Leads";
        pendingLeadsText.value = "Pending Leads";
      } else if (totalSales.value) {
        rawLeads.value = 120;
        followUpLeads.value = 80;
        pendingLeads.value = 40;
        rawLeadsText.value = "New Sales";
        followUpLeadsText.value = "In- Progresss";
        pendingLeadsText.value = "Sales Won";
      } else {
        rawLeads.value = 100;
        followUpLeads.value = 80;
        pendingLeads.value = 120;
        rawLeadsText.value = "Pending";
        followUpLeadsText.value = "Follow up";
        pendingLeadsText.value = "Collected";
      }
    }
  }

  String totalCount(int num) {
    final data = currentDashboardData;

    if (num == 1) {
      return data?.totalCount.title ??
          (selectedSubTab.value == 'Marketing'
              ? "Total Leads"
              : selectedSubTab.value == 'Sales'
              ? "Total Sales"
              : "Total Accounts");
    } else if (num == 2) {
      if (data?.totalCount != null) {
        final count = data!.totalCount.count;
        if (totalMarketing.value) {
          return count.toString();
        } else {
          return "₹ ${_formatCurrency(count)}";
        }
      }
      if (totalMarketing.value) {
        return "98";
      } else if (totalSales.value) {
        return "₹ 2,45,000";
      } else if (totalAccounts.value) {
        return "₹ 2,45,000";
      }
    } else {
      if (data?.totalCount != null) {
        final change = data!.totalCount.percentageChange;
        final sign = change >= 0 ? "+" : "";
        return "$sign${change.toStringAsFixed(1)}%";
      }
      if (totalMarketing.value) {
        return "+5.3%";
      } else if (totalSales.value) {
        return "+6.8%";
      } else if (totalAccounts.value) {
        return "+7.3%";
      }
    }
    return "";
  }

  String _formatCurrency(int amount) {
    if (amount >= 100000) {
      return "${(amount / 100000).toStringAsFixed(2)}L";
    } else if (amount >= 1000) {
      return "${(amount / 1000).toStringAsFixed(0)}K";
    }
    return amount.toString();
  }

  String formatCurrency(int amount) => _formatCurrency(amount);

  void toggleCRMVRM(bool isCRM) {
    isCRMSelected.value = isCRM;
  }

  void toggleMainTab(String type) {
    selectedMainTab.value = type;
    updateDashboardUI();
    leadSectionWidget();
  }

  void toggleMarketingSalesAccounts(String type) {
    selectedSubTab.value = type;
    if (type == 'Marketing') {
      totalMarketing.value = true;
      totalSales.value = false;
      totalAccounts.value = false;
    } else if (type == 'Sales') {
      totalMarketing.value = false;
      totalSales.value = true;
      totalAccounts.value = false;
    } else if (type == 'Accounts') {
      totalMarketing.value = false;
      totalSales.value = false;
      totalAccounts.value = true;
    } else if (type == 'Order') {
      totalMarketing.value = false;
      totalSales.value = false;
      totalAccounts.value = false;
    }
    updateDashboardUI();
    leadSectionWidget();
  }

  final selectedSecTab = 'Enquiry Received'.obs;

  void toggleSecondaryTab(String tabName) {
    selectedSecTab.value = tabName;
    selectedThirdTab.value = 'All';
  }

  final selectedThirdTab = 'All'.obs;

  void toggleThirdTab(String tabName) {
    selectedThirdTab.value = tabName;
  }

  @override
  void onInit() {
    super.onInit();
    if (hasAnyDashboardPermission) {
      fetchDashboardData();
      fetchLeads();
    }
  }

  final selectedAssignee = ''.obs;

  Future<void> assignLead(String leadId, String assigneeName) async {
    selectedAssignee.value = assigneeName;
    _showSuccessMessage(leadId, assigneeName);
  }

  void _showSuccessMessage(String leadId, String assignedTo) {
    Get.dialog(
      Material(
        color: Colors.white,
        child: PopScope(
          canPop: false,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildAnimatedTick(),
              const Gap(30),
              Text(
                'Lead $leadId is assigned to \n $assignedTo successfully',
                style: MyTexts.medium18.copyWith(color: const Color(0xFF4CAF50)),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
      barrierColor: Colors.white,
    );

    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pop(Get.overlayContext!);
    });
  }

  Future<void> fetchDashboardData() async {
    try {
      isLoading.value = true;

      // Fetch all three dashboard types in one API call
      final response = await _dashboardService.getDashboard();
      allDashboardData.value = response.data;

      // Update UI with current tab's data
      // updateDashboardUI();
    } catch (e) {
      debugPrint('Error fetching dashboard: $e');
      // Keep existing hardcoded values on error
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchLeads() async {
    try {
      isLoading.value = true;
      // Call service to get data
      final response = await _dashboardService.getLeads();
      leads.assignAll(response.data);

      if (leads.isEmpty) {
        _setMockLeads();
      }
    } catch (e) {
      debugPrint('Error fetching leads: $e');
      _setMockLeads();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshDashboard() async {
    await Future.wait([fetchDashboardData(), fetchLeads()]);
  }

  void _setMockLeads() {
    leads.assignAll([
      Lead(
        id: '1',
        leadId: '#54351316546',
        merchantProfileId: 'm1',
        source: 'Inbound',
        moduleType: 'Product',
        isOutbound: false,
        status: 'Enquiry Received',
        isCompany: false,
        customerName: 'Rohit Kumar',
        productName: 'Cement',
        location: 'Whitefield',
        distance: '15 km',
        priority: 'High',
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      ),
      Lead(
        id: '2',
        leadId: '#54351316547',
        merchantProfileId: 'm1',
        source: 'Outbound',
        moduleType: 'Product',
        isOutbound: true,
        status: 'Lead Captured',
        isCompany: false,
        customerName: 'Naman Shrewa',
        productName: 'Sand',
        location: 'Koramangala',
        distance: '8 km',
        priority: 'Medium',
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      ),
      Lead(
        id: '3',
        leadId: '#54351316548',
        merchantProfileId: 'm1',
        source: 'Referral',
        moduleType: 'Service',
        isOutbound: false,
        status: 'Lead Qualified',
        isCompany: true,
        companyName: 'Technect Corp',
        customerName: 'Amit Shah',
        productName: 'Concrete Repair',
        location: 'Jayanagar',
        distance: '12 km',
        priority: 'High',
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      ),
      Lead(
        id: '4',
        leadId: '#54351316549',
        merchantProfileId: 'm1',
        source: 'Inbound',
        moduleType: 'Product',
        isOutbound: false,
        status: 'Enquiry Received',
        isCompany: false,
        customerName: 'John Doe',
        productName: 'Bricks',
        location: 'Indiranagar',
        distance: '5 km',
        priority: 'Medium',
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      ),
      Lead(
        id: '5',
        leadId: '#54351316550',
        merchantProfileId: 'm1',
        source: 'Return',
        moduleType: 'Fleet',
        isOutbound: false,
        status: 'Lead Captured',
        isCompany: true,
        companyName: 'Return Co',
        customerName: 'Sarah Connor',
        productName: 'Truck Rental',
        location: 'Electronic City',
        distance: '20 km',
        priority: 'Medium',
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      ),
      Lead(
        id: '6',
        leadId: '#54351316551',
        merchantProfileId: 'm1',
        source: 'Inbound',
        moduleType: 'Product',
        isOutbound: false,
        status: 'Lead Assigned',
        isCompany: false,
        customerName: 'Vivek Sharma',
        productName: 'TMT Steel',
        location: 'Marathahalli',
        distance: '10 km',
        priority: 'High',
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      ),
    ]);
  }

  void updateDashboardUI() {
    final data = currentDashboardData;
    if (data == null) return;
    if (data.statCards.isNotEmpty) {
      rawLeads.value = data.statCards[0].value;
      rawLeadsText.value = data.statCards[0].title;

      if (data.statCards.length > 1) {
        followUpLeads.value = data.statCards[1].value;
        followUpLeadsText.value = data.statCards[1].title;
      }

      if (data.statCards.length > 2) {
        pendingLeads.value = data.statCards[2].value;
        pendingLeadsText.value = data.statCards[2].title;
      }
    }

    if (data.funnelData.isNotEmpty) {
      funnelData.value = data.funnelData
          .map((f) => {'label': f.label, 'count': f.count, 'color': _parseColor(f.color)})
          .toList();
    }

    if (data.productChart.isNotEmpty) {
      productA.value = data.productChart.map((p) => p.productA.toDouble()).toList();
      productB.value = data.productChart.map((p) => p.productB.toDouble()).toList();
    }
  }

  Color _parseColor(String colorString) {
    final hex = colorString.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  void navigtionInLead() {
    if (totalMarketing.value) {
      Get.toNamed(Routes.Marketing, arguments: {"isMarketing": true});
    } else if (totalSales.value) {
      Get.toNamed(Routes.SALES, arguments: {"isMarketing": true});
    } else {
      Get.toNamed(Routes.ACCOUNT_LEAD, arguments: {"isMarketing": true});
    }
  }

  final months = <String>['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN'];
  final productA = <double>[40, 30, 60, 45, 70, 50].obs;
  final productB = <double>[20, 45, 25, 55, 30, 40].obs;

  final showA = true.obs;
  final showB = true.obs;

  void toggleA() => showA.toggle();
  void toggleB() => showB.toggle();

  bool get hasAnyDashboardPermission {
    return true; // Simplified for now
  }

  // Placeholder for granular permission checking per tab
  bool canShowCurrentTab() {
    return hasAnyDashboardPermission;
  }

  Widget _buildAnimatedTick() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 1000),
      builder: (context, value, child) {
        return Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF4CAF50).withOpacity(0.15),
            border: Border.all(color: const Color(0xFF4CAF50), width: 3.5),
          ),
          child: Center(
            child: Transform.scale(
              scale: value,
              child: const Icon(Icons.check, color: Color(0xFF4CAF50), size: 60),
            ),
          ),
        );
      },
    );
  }
}
