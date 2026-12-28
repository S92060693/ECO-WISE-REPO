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
      
    );
  }
}