import 'package:cached_network_image/cached_network_image.dart';
import 'package:construction_technect/app/core/utils/colors.dart';
import 'package:construction_technect/app/core/utils/text_theme.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Connection/controllers/connection_inbox_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Connection/views/incoming_model.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ConnectionInboxView extends GetView<ConnectionInboxController> {
  const ConnectionInboxView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Connection Inbox', style: MyTexts.bold20),
        backgroundColor: Colors.white,
        elevation: 0,
        // leading: IconButton(
        //   icon: const Icon(Icons.arrow_back, color: Colors.black),
        //   onPressed: () => Get.back(),
        // ),
      ),
      body: Column(
        children: [
          _buildSearchAndFilter(),
          _buildMainTabs(),
          _buildSubTabs(),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              return controller.selectedTabIndex.value == 0
                  ? _buildIncomingList()
                  : _buildOutgoingList();
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        onChanged: (value) => controller.searchConnections(value),
        decoration: InputDecoration(
          hintText: 'Search connections...',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: MyColors.primary),
          ),
          filled: true,
          fillColor: Colors.grey.shade50,
        ),
      ),
    );
  }

  Widget _buildMainTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 60),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: MyColors.gra54EA, // Slightly darker yellow
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Expanded(child: _buildTabButton("Received", 0)),
          Expanded(child: _buildTabButton("Sent", 1)),
        ],
      ),
    );
  }

  Widget _buildTabButton(String label, int index) {
    return Obx(() {
      final isSelected = controller.selectedTabIndex.value == index;
      return GestureDetector(
        onTap: () => controller.onTabChanged(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF1B2F62) : Colors.transparent,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF1B2F62).withValues(alpha: 0.7),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildSubTabs() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: List.generate(
            controller.subTabOptions.length,
            (index) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Obx(() {
                final isSelected = controller.selectedSubTabIndex.value == index;
                return ChoiceChip(
                  label: Text(controller.subTabOptions[index]),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) controller.onSubTabChanged(index);
                  },
                  selectedColor: MyColors.primary.withValues(alpha: 0.1),
                  labelStyle: TextStyle(
                    color: isSelected ? MyColors.primary : Colors.black87,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  backgroundColor: Colors.grey.shade100,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: isSelected ? MyColors.primary : Colors.transparent),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIncomingList() {
    return Obx(() {
      final connections = controller.filteredIncomingConnections;
      if (connections.isEmpty) {
        return _buildEmptyState("No incoming requests found");
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: connections.length,
        itemBuilder: (context, index) {
          final item = connections[index];
          return ReceivedConnectionCard(
            item: item,
            onAccept: () => controller.acceptConnection(item.id),
            onReject: () => controller.rejectConnection(item.id),
            onBlock: () => controller.blockConnection(item.id),
          );
        },
      );
    });
  }

  Widget _buildOutgoingList() {
    return Obx(() {
      final connections = controller.filteredOutgoingConnections;
      if (connections.isEmpty) {
        return _buildEmptyState("No sent requests found");
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: connections.length,
        itemBuilder: (context, index) {
          final item = connections[index];
          return ConnectionCard(item: item, onAction: () => controller.withdrawRequest(item.id));
        },
      );
    });
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_search_outlined, size: 64, color: Colors.grey.shade300),
          const Gap(16),
          Text(message, style: MyTexts.medium16.copyWith(color: Colors.grey)),
        ],
      ),
    );
  }
}

class ReceivedConnectionCard extends StatelessWidget {
  final IncomingConnection item;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onBlock;

  const ReceivedConnectionCard({
    super.key,
    required this.item,
    required this.onAccept,
    required this.onReject,
    required this.onBlock,
  });

  @override
  Widget build(BuildContext context) {
    final owner = item.connectorProfile?.owner ?? item.merchantProfile?.owner;
    final name = owner != null
        ? "${owner.firstName ?? ''} ${owner.lastName ?? ''}"
        : (item.connectorProfile?.verificationDetails?.name ??
              item.connectorProfile?.pocDetails?.pocName ??
              item.merchantProfile?.businessName ??
              "Unknown");

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: MyColors.primary.withValues(alpha: 0.1),
            child: ClipOval(
              child: CachedNetworkImage(
                imageUrl: owner?.profilePicture ?? '',
                placeholder: (context, url) => const CircularProgressIndicator(strokeWidth: 2),
                errorWidget: (context, url, error) =>
                    const Icon(Icons.person, color: MyColors.primary),
                fit: BoxFit.cover,
                width: 50,
                height: 50,
              ),
            ),
          ),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: MyTexts.bold14),
                const Gap(2),
                Text(
                  item.type == "connector" ? "Partner Request" : "Merchant Request",
                  style: MyTexts.medium12.copyWith(color: Colors.grey),
                ),
                const Gap(4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getStatusColor(item.status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    item.status.toUpperCase(),
                    style: MyTexts.bold12.copyWith(color: _getStatusColor(item.status)),
                  ),
                ),
              ],
            ),
          ),
          _buildActionButtons(),
          const Gap(8),
          Text(_timeAgo(item.requestedAt), style: MyTexts.medium10.copyWith(color: Colors.black38)),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    if (item.status == "blocked") {
      return const SizedBox.shrink();
    }

    return Row(
      children: [
        if (item.status == "pending") ...[
          _buildIconButton(Icons.check, Colors.green, onAccept),
          const Gap(8),
          _buildIconButton(Icons.close, Colors.red, onReject),
          const Gap(8),
        ],
        _buildIconButton(Icons.block_outlined, Colors.black54, onBlock),
      ],
    );
  }

  Widget _buildIconButton(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'accepted':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      case 'blocked':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  String _timeAgo(DateTime? dateTime) {
    if (dateTime == null) return '';
    final difference = DateTime.now().difference(dateTime);
    if (difference.inDays > 7) {
      return DateFormat('dd MMM').format(dateTime);
    } else if (difference.inDays >= 1) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours >= 1) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes >= 1) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}

class ConnectionCard extends StatelessWidget {
  final dynamic item;
  final VoidCallback onAction;

  const ConnectionCard({super.key, required this.item, required this.onAction});

  @override
  Widget build(BuildContext context) {
    final owner = item.connectorProfile?.owner ?? item.merchantProfile?.owner;
    final name = owner != null
        ? "${owner.firstName ?? ''} ${owner.lastName ?? ''}"
        : (item.connectorProfile?.verificationDetails?.name ??
              item.connectorProfile?.pocDetails?.pocName ??
              item.merchantProfile?.businessName ??
              "Unknown");

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: MyColors.primary.withValues(alpha: 0.1),
            child: ClipOval(
              child: CachedNetworkImage(
                imageUrl: owner?.profilePicture ?? '',
                placeholder: (context, url) => const CircularProgressIndicator(strokeWidth: 2),
                errorWidget: (context, url, error) =>
                    const Icon(Icons.person, color: MyColors.primary),
                fit: BoxFit.cover,
                width: 50,
                height: 50,
              ),
            ),
          ),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: MyTexts.bold14),
                const Gap(2),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getStatusColor(item.status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    item.status.toUpperCase(),
                    style: MyTexts.bold10.copyWith(color: _getStatusColor(item.status)),
                  ),
                ),
              ],
            ),
          ),
          if (item.status == "accepted")
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: MyColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                minimumSize: const Size(0, 32),
                elevation: 0,
              ),
              child: const Text("Message"),
            )
          else if (item.status == "pending")
            TextButton(
              onPressed: onAction,
              child: const Text(
                "Withdraw",
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'accepted':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      case 'blocked':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }
}
