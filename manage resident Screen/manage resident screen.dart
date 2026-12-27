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