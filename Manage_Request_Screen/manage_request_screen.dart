import 'package:flutter/material.dart';

import '../widgets/eco_wise_subscreen_scaffold.dart';

class ManageRequestsScreen extends StatefulWidget {
  const ManageRequestsScreen({super.key});

  @override
  State<ManageRequestsScreen> createState() => _ManageRequestsScreenState();
}

class _ManageRequestsScreenState extends State<ManageRequestsScreen> {

  int _selectedTab = 0; // 0: Pending, 1: Approved, 2: Declined
  final Map<String, TextEditingController> _noteControllers = {};

  TextEditingController _controllerFor(String id) {
    return _noteControllers.putIfAbsent(id, TextEditingController.new);
  }

  @override
  void initState() {
    super.initState();
    FirebaseInquiryService.ensureSync();
  }

  @override
  void dispose() {
    for (final c in _noteControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _approve(InquiryRecord record) async {
    final note = _controllerFor(record.id).text.trim();
    try {
      await FirebaseInquiryService.approveInquiry(record.id, note: note)
          .timeout(const Duration(seconds: 10));
      if (!mounted) return;
      _controllerFor(record.id).clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${record.code} approved')),
      );
    } on TimeoutException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Connection timed out. Please try again.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.code == 'permission-denied'
                ? 'Firebase permission denied. Please check Firestore security rules.'
                : 'Failed to approve inquiry: ${e.message ?? e.code}',
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Unable to approve inquiry in Firebase.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  Future<void> _decline(InquiryRecord record) async {
    final reason = _controllerFor(record.id).text.trim();
    if (reason.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a decline reason note before declining.'),
        ),
      );
      return;
    }
    try {
      await FirebaseInquiryService.declineInquiry(record.id, reason: reason)
          .timeout(const Duration(seconds: 10));
      if (!mounted) return;
      _controllerFor(record.id).clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${record.code} declined')),
      );
    } on TimeoutException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Connection timed out. Please try again.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.code == 'permission-denied'
                ? 'Firebase permission denied. Please check Firestore security rules.'
                : 'Failed to decline inquiry: ${e.message ?? e.code}',
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Unable to decline inquiry in Firebase.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = EcoWiseSubscreenScaffold.primaryGreen;
    const primaryYellow = EcoWiseSubscreenScaffold.primaryYellow;
    const borderTint = EcoWiseSubscreenScaffold.borderTint;

    return EcoWiseSubscreenScaffold(
      title: 'Manage Inquiries',
      subtitle: 'Approve inquiries for assignment or decline with a reason.',
      icon: Icons.assignment_outlined,
      showNotificationDot: false,
      onNotificationsTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => const AdminNotificationsScreen(),
        ),
      ),
      
      child: ValueListenableBuilder<List<InquiryRecord>>(
        valueListenable: EcoWiseStore.inquiries,
        builder: (context, allItems, _) {
          final pendingCount = allItems
              .where((item) => item.status == InquiryStatus.pending)
              .length;
          final approvedCount = allItems
              .where(
                (item) =>
                    item.status == InquiryStatus.approved ||
                    item.status == InquiryStatus.assigned ||
                    item.status == InquiryStatus.scheduled ||
                    item.status == InquiryStatus.onTheWay ||
                    item.status == InquiryStatus.collected ||
                    item.status == InquiryStatus.completed,
              )
              .length;
          final declinedCount = allItems
              .where((item) => item.status == InquiryStatus.declined)
              .length;

          final filtered = allItems.where((item) {
            if (_selectedTab == 0) {
              return item.status == InquiryStatus.pending;
            }
            if (_selectedTab == 1) {
              return item.status == InquiryStatus.approved ||
                  item.status == InquiryStatus.assigned ||
                  item.status == InquiryStatus.scheduled ||
                  item.status == InquiryStatus.onTheWay ||
                  item.status == InquiryStatus.collected ||
                  item.status == InquiryStatus.completed;
            }
            return item.status == InquiryStatus.declined;
          }).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _tabPill(0, 'Pending ($pendingCount)'),
                  const SizedBox(width: 8),
                  _tabPill(1, 'Approved ($approvedCount)'),
                  const SizedBox(width: 8),
                  _tabPill(2, 'Declined ($declinedCount)'),
                ],
              ),
              const SizedBox(height: 14),
              if (filtered.isEmpty)
                EcoWiseEmptyStateCard(
                  icon: Icons.assignment_outlined,
                  title:
                      'No ${['pending', 'approved', 'declined'][_selectedTab]} inquiries',
                  message: 'Resident pickup inquiries will appear here.',
                )
              else
                Column(
                  children: List.generate(filtered.length, (index) {
                    final item = filtered[index];
                    final loc =
                        item.location.isNotEmpty ? item.location : item.mapLink;

                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == filtered.length - 1 ? 0 : 12,
                      ),
                      child: Container(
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
                                  item.code,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black54,
                                  ),
                                ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: item.status == InquiryStatus.declined
                                      ? Colors.red.withValues(alpha: 0.12)
                                      : primaryYellow,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  item.status == InquiryStatus.onTheWay
                                      ? 'On the way'
                                      : item.status.name[0].toUpperCase() +
                                          item.status.name.substring(1),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: item.status == InquiryStatus.declined
                                        ? Colors.red.shade800
                                        : primaryGreen,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.residentName,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: primaryGreen,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: item.categories
                                .map(
                                  (cat) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          primaryGreen.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      cat,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: primaryGreen,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                          if (loc.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 15,
                                  color: primaryGreen,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    loc,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 6),
                          Text(
                            item.description,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formatEcoWiseDate(item.createdAt),
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                          if (item.status == InquiryStatus.pending) ...[
                            const SizedBox(height: 12),
                            TextField(
                              controller: _controllerFor(item.id),
                              maxLines: 2,
                              onTapOutside: (_) =>
                                  FocusManager.instance.primaryFocus?.unfocus(),
                              style: EcoWiseDropdownStyle.valueTextStyle,
                              decoration: EcoWiseDropdownStyle.inputDecoration(
                                hintText:
                                    'Add note (optional for Approve, required for Decline)',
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
                                      onPressed: () => _decline(item),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.red,
                                        side:
                                            const BorderSide(color: Colors.red),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                      child: const Text(
                                        'Decline',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: SizedBox(
                                    height: 44,
                                    child: ElevatedButton(
                                      onPressed: () => _approve(item),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: primaryGreen,
                                        foregroundColor: primaryYellow,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                      child: const Text(
                                        'Approve',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ] else if (item.adminNote.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color:
                                    EcoWiseSubscreenScaffold.cardBackgroundColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                item.status == InquiryStatus.declined
                                    ? 'Decline Reason: ${item.adminNote}'
                                    : 'Note: ${item.adminNote}',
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
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
      
  Widget _tabPill(int index, String label) {
    const primaryGreen = EcoWiseSubscreenScaffold.primaryGreen;
    const primaryYellow = EcoWiseSubscreenScaffold.primaryYellow;
    final selected = _selectedTab == index;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTab = index),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? primaryGreen : const Color(0xFFECECEC),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: selected ? primaryYellow : primaryGreen,
              ),
            ),
          ),
        ),
      ),
    );
  }
}