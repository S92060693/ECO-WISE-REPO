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

