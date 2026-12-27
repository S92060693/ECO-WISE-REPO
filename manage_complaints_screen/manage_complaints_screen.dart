import 'package:flutter/material.dart';

import '../services/eco_wise_store.dart';
import '../widgets/eco_wise_subscreen_scaffold.dart';
import 'admin_notifications_screen.dart';
import 'complaint_history_screen.dart';

class ManageComplaintsScreen extends StatefulWidget {
  const ManageComplaintsScreen({super.key});

  @override
  State<ManageComplaintsScreen> createState() => _ManageComplaintsScreenState();
}

class _ManageComplaintsScreenState extends State<ManageComplaintsScreen> {
  int _selectedSide = 0; // 0: Resident Complains, 1: Driver Complains
  final Map<String, TextEditingController> _noteControllers = {};

  TextEditingController _controllerFor(String key) {
    return _noteControllers.putIfAbsent(key, TextEditingController.new);
  }

  @override
  void dispose() {
    for (final c in _noteControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _updateResidentComplaint(ComplaintRecord item, String newStatus) {
    final note = _controllerFor('R_${item.id}').text.trim();
    if (note.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus == 'Declined'
                ? 'Please enter a decline reason note.'
                : 'Please add a note before marking Done.',
          ),
        ),
      );
      return;
    }
    ComplaintHistoryStore.updateComplaintStatus(
      id: item.id,
      status: newStatus,
      adminNote: note,
    );
    _controllerFor('R_${item.id}').clear();
  }
  void _updateDriverComplaint(
    DriverComplaintRecord item,
    AdminComplaintStatus newStatus,
  ) {
    final note = _controllerFor('D_${item.id}').text.trim();
    if (note.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus == AdminComplaintStatus.declined
                ? 'Please enter a decline reason note.'
                : 'Please add a note before marking Done.',
          ),
        ),
      );
      return;
    }
    EcoWiseStore.updateDriverComplaintStatus(
      id: item.id,
      status: newStatus,
      note: note,
    );
    _controllerFor('D_${item.id}').clear();
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = EcoWiseSubscreenScaffold.primaryGreen;
    const primaryYellow = EcoWiseSubscreenScaffold.primaryYellow;

    return EcoWiseSubscreenScaffold(
      title: 'Manage Complaints',
      subtitle: 'Review Resident and Driver complaints with compulsory notes.',
      icon: Icons.report_problem_outlined,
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
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _selectedSide = 0),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: _selectedSide == 0
                          ? primaryGreen
                          : const Color(0xFFECECEC),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Resident Complains',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color:
                            _selectedSide == 0 ? primaryYellow : primaryGreen,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _selectedSide = 1),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: _selectedSide == 1
                          ? primaryGreen
                          : const Color(0xFFECECEC),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Driver Complains',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color:
                            _selectedSide == 1 ? primaryYellow : primaryGreen,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_selectedSide == 0)
            _buildResidentComplaintsList()
          else
            _buildDriverComplaintsList(),
        ],
      ),
    );
  }
Widget _buildResidentComplaintsList() {
    return ValueListenableBuilder<List<ComplaintRecord>>(
      valueListenable: ComplaintHistoryStore.complaints,
      builder: (context, items, _) {
        if (items.isEmpty) {
          return const EcoWiseEmptyStateCard(
            icon: Icons.report_problem_outlined,
            title: 'No resident complaints',
            message: 'Submitted resident complaints will appear here.',
          );
        }

        return Column(
          children: List.generate(items.length, (index) {
            final item = items[index];
            final locationText =
                item.location.isNotEmpty ? item.location : item.mapLink;
            final isPending = item.status.toLowerCase() == 'pending';

            return Padding(
              padding: EdgeInsets.only(
                bottom: index == items.length - 1 ? 0 : 12,
              ),
              child: _complaintActionCard(
                id: item.id,
                title: item.issueTypes.join(', '),
                details: item.details,
                meta: locationText.isNotEmpty
                    ? '$locationText • ${formatEcoWiseDate(item.submittedAt)}'
                    : formatEcoWiseDate(item.submittedAt),
                status: item.status,
                adminNote: item.adminNote,
                isPending: isPending,
                controller: _controllerFor('R_${item.id}'),
                onDone: () => _updateResidentComplaint(item, 'Done'),
                onDecline: () => _updateResidentComplaint(item, 'Declined'),
              ),
            );
          }),
        );
      },
    );
  }
  Widget _buildDriverComplaintsList() {
    return ValueListenableBuilder<List<DriverComplaintRecord>>(
      valueListenable: EcoWiseStore.driverComplaints,
      builder: (context, items, _) {
        if (items.isEmpty) {
          return const EcoWiseEmptyStateCard(
            icon: Icons.local_shipping_outlined,
            title: 'No driver complaints',
            message: 'Issues reported by truck drivers will appear here.',
          );
        }

        return Column(
          children: List.generate(items.length, (index) {
            final item = items[index];
            final statusText = item.status == AdminComplaintStatus.done
                ? 'Done'
                : (item.status == AdminComplaintStatus.declined
                    ? 'Declined'
                    : 'Pending');

            return Padding(
              padding: EdgeInsets.only(
                bottom: index == items.length - 1 ? 0 : 12,
              ),
              child: _complaintActionCard(
                id: item.id,
                title: '${item.issueType} (${item.driverName})',
                details: item.details,
                meta: formatEcoWiseDate(item.createdAt),
                status: statusText,
                adminNote: item.adminNote,
                isPending: item.status == AdminComplaintStatus.pending,
                controller: _controllerFor('D_${item.id}'),
                onDone: () => _updateDriverComplaint(
                  item,
                  AdminComplaintStatus.done,
                ),
                onDecline: () => _updateDriverComplaint(
                  item,
                  AdminComplaintStatus.declined,
                ),
              ),
            );
          }),
        );
      },
    );
  }
  
  Widget _complaintActionCard({
    required String id,
    required String title,
    required String details,
    required String meta,
    required String status,
    required String adminNote,
    required bool isPending,
    required TextEditingController controller,
    required VoidCallback onDone,
    required VoidCallback onDecline,
  }) {
    const primaryGreen = EcoWiseSubscreenScaffold.primaryGreen;
    const primaryYellow = EcoWiseSubscreenScaffold.primaryYellow;
    const borderTint = EcoWiseSubscreenScaffold.borderTint;
    final isDeclined = status.toLowerCase() == 'declined';
    final isDone = status.toLowerCase() == 'done';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderTint),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                id,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.black54,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDeclined
                      ? Colors.red.withValues(alpha: 0.12)
                      : (isDone ? primaryGreen : primaryYellow),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isDeclined
                        ? Colors.red.shade800
                        : (isDone ? primaryYellow : primaryGreen),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: primaryGreen,
            ),
          ),
          if (details.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              details,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            ),
             ],
          const SizedBox(height: 6),
          Text(
            meta,
            style: const TextStyle(fontSize: 11.5, color: Colors.black54),
          ),
          if (isPending) ...[
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 2,
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              decoration: InputDecoration(
                hintText: 'Add note (required for Done & Decline) *',
                hintStyle: const TextStyle(fontSize: 12),
                filled: true,
                fillColor: const Color(0xFFECECEC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(12),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: OutlinedButton(
                      onPressed: onDecline,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
child: const Text(
                        'Decline',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton(
                      onPressed: onDone,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        foregroundColor: primaryYellow,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Done',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ] else if (adminNote.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: EcoWiseSubscreenScaffold.cardBackgroundColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                isDeclined ? 'Decline Reason: $adminNote' : 'Note: $adminNote',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: primaryGreen,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
