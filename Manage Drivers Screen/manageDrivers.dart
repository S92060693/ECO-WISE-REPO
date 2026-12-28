import 'package:flutter/material.dart';

import '../services/eco_wise_store.dart';
import '../widgets/eco_wise_subscreen_scaffold.dart';
import 'admin_notifications_screen.dart';

class ManageDriversScreen extends StatefulWidget {
  const ManageDriversScreen({super.key});

  @override
  State<ManageDriversScreen> createState() => _ManageDriversScreenState();
}

class _ManageDriversScreenState extends State<ManageDriversScreen> {
  int _selectedTab = 0; // 0: Requests, 1: Approved, 2: Disapproved

  Future<void> _disapproveDriver(DriverAccountRecord driver) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Disapprove Driver',
          style: TextStyle(
            color: EcoWiseSubscreenScaffold.primaryGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Enter reason for disapproval...',
            filled: true,
            fillColor: const Color(0xFFECECEC),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isEmpty) return;
              Navigator.pop(dialogContext, text);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Disapprove'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (reason == null || !mounted) return;
    EcoWiseStore.updateDriverStatus(
      id: driver.id,
      status: AccountApprovalStatus.disapproved,
      note: reason,
    );
  }

  Future<void> _confirmRemove(DriverAccountRecord driver) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Remove Driver',
          style: TextStyle(
            color: EcoWiseSubscreenScaffold.primaryGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text('Remove "${driver.fullName}" from ECO WISE?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      EcoWiseStore.removeDriver(driver.id);
    }
  }
 @override
  Widget build(BuildContext context) {
    const primaryGreen = EcoWiseSubscreenScaffold.primaryGreen;
    const primaryYellow = EcoWiseSubscreenScaffold.primaryYellow;
    const borderTint = EcoWiseSubscreenScaffold.borderTint;

    return EcoWiseSubscreenScaffold(
      title: 'Manage Drivers',
      subtitle: 'Review driver registrations and manage approved accounts.',
      icon: Icons.badge_outlined,
      showNotificationDot: false,
      onNotificationsTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => const AdminNotificationsScreen(),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _tabPill(0, 'Requests'),
              const SizedBox(width: 8),
              _tabPill(1, 'Approved'),
              const SizedBox(width: 8),
              _tabPill(2, 'Disapproved'),
            ],
          ),
          const SizedBox(height: 14),
          ValueListenableBuilder<List<DriverAccountRecord>>(
            valueListenable: EcoWiseStore.drivers,
            builder: (context, allDrivers, _) {
              final targetStatus = _selectedTab == 0
                  ? AccountApprovalStatus.pending
                  : (_selectedTab == 1
                      ? AccountApprovalStatus.approved
                      : AccountApprovalStatus.disapproved);
              final items = allDrivers
                  .where((d) => d.status == targetStatus)
                  .toList();

              if (items.isEmpty) {
                final label =
                    ['pending', 'approved', 'disapproved'][_selectedTab];
                return EcoWiseEmptyStateCard(
                  icon: Icons.badge_outlined,
                  title: 'No $label drivers',
                  message: 'Driver accounts in this section will appear here.',
                );
              }
