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
