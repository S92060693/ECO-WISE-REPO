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
  void _resetForm() {
    _regNoController.clear();
    _formKey.currentState?.reset();
    setState(() {
      _selectedModel = null;
      _selectedDriverId = null;
      _editingTruckId = null;
    });
  }

  void _startEdit(TruckRecord truck) {
    setState(() {
      _editingTruckId = truck.id;
      _regNoController.text = truck.regNo;
      _selectedModel = truck.model;
      _selectedDriverId = truck.driverId;
      _selectedTab = 0;
    });
  }

  void _submit(List<DriverAccountRecord> availableDrivers) {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedModel == null || _selectedDriverId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select model and driver.')),
      );
      return;
    }
    
    final driver =
        availableDrivers.firstWhere((d) => d.id == _selectedDriverId);
    final error = _editingTruckId != null
        ? EcoWiseStore.updateTruck(
            id: _editingTruckId!,
            regNo: _regNoController.text,
            model: _selectedModel!,
            driverId: driver.id,
            driverName: driver.fullName,
          )
        : EcoWiseStore.addTruck(
            regNo: _regNoController.text,
            model: _selectedModel!,
            driverId: driver.id,
            driverName: driver.fullName,
          );

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }