import 'package:flutter/material.dart';

import '../services/eco_wise_store.dart';
import '../widgets/eco_wise_subscreen_scaffold.dart';
import 'admin_notifications_screen.dart';

class ManageTrucksScreen extends StatefulWidget {
  const ManageTrucksScreen({super.key});

  @override
  State<ManageTrucksScreen> createState() => _ManageTrucksScreenState();
}

class _ManageTrucksScreenState extends State<ManageTrucksScreen> {
  int _selectedTab = 0; // 0: Add Truck, 1: Assigned Trucks
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _regNoController = TextEditingController();

  String? _selectedModel;
  String? _selectedDriverId;
  String? _editingTruckId;

  @override
  void dispose() {
    _regNoController.dispose();
    super.dispose();
  }