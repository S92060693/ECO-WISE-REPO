import 'package:flutter/material.dart';

import '../services/eco_wise_store.dart';
import '../widgets/eco_wise_subscreen_scaffold.dart';
import 'admin_notifications_screen.dart';

class ManageResidentsScreen extends StatefulWidget {
  const ManageResidentsScreen({super.key});

  @override
  State<ManageResidentsScreen> createState() => _ManageResidentsScreenState();
}

class _ManageResidentsScreenState extends State<ManageResidentsScreen> {
  int _selectedTab = 0; // 0: Requests, 1: Approved, 2: Disapproved

  Future<void> _disapproveResident(ResidentAccountRecord resident) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Disapprove Resident',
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
    EcoWiseStore.updateResidentStatus(
      id: resident.id,
      status: AccountApprovalStatus.disapproved,
      note: reason,
    );
  }

  Future<void> _confirmRemove(ResidentAccountRecord resident) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Remove Resident',
          style: TextStyle(
            color: EcoWiseSubscreenScaffold.primaryGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text('Remove "${resident.fullName}" from ECO WISE?'),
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
      EcoWiseStore.removeResident(resident.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = EcoWiseSubscreenScaffold.primaryGreen;
    const primaryYellow = EcoWiseSubscreenScaffold.primaryYellow;
    const borderTint = EcoWiseSubscreenScaffold.borderTint;

    return EcoWiseSubscreenScaffold(
      title: 'Manage Residents',
      subtitle: 'Review resident registrations and manage verified members.',
      icon: Icons.groups_outlined,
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
          ValueListenableBuilder<List<ResidentAccountRecord>>(
            valueListenable: EcoWiseStore.residents,
            builder: (context, allResidents, _) {
              final targetStatus = _selectedTab == 0
                  ? AccountApprovalStatus.pending
                  : (_selectedTab == 1
                      ? AccountApprovalStatus.approved
                      : AccountApprovalStatus.disapproved);
              final items = allResidents
                  .where((r) => r.status == targetStatus)
                  .toList();

              if (items.isEmpty) {
                final label =
                    ['pending', 'approved', 'disapproved'][_selectedTab];
                return EcoWiseEmptyStateCard(
                  icon: Icons.groups_outlined,
                  title: 'No $label residents',
                  message: 'Resident accounts in this section will appear here.',
                );
              }