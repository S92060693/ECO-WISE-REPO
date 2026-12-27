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
     ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _editingTruckId != null
              ? 'Truck updated successfully'
              : 'Truck added and assigned to ${driver.fullName}',
        ),
      ),
    );
    _resetForm();
    setState(() => _selectedTab = 1);
  }

  Future<void> _confirmDelete(TruckRecord truck) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Truck',
          style: TextStyle(
            color: EcoWiseSubscreenScaffold.primaryGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text('Delete truck ${truck.regNo} (${truck.model})?'),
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      EcoWiseStore.deleteTruck(truck.id);
    }
  }
@override
  Widget build(BuildContext context) {
    const primaryGreen = EcoWiseSubscreenScaffold.primaryGreen;
    const primaryYellow = EcoWiseSubscreenScaffold.primaryYellow;
    const borderTint = EcoWiseSubscreenScaffold.borderTint;

    return EcoWiseSubscreenScaffold(
      title: 'Manage Trucks',
      subtitle: 'Add trucks, assign one driver per truck, or manage the fleet.',
      icon: Icons.local_shipping_outlined,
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
              _tabPill(0, _editingTruckId != null ? 'Edit Truck' : 'Add Truck'),
              const SizedBox(width: 8),
              _tabPill(1, 'Assigned Trucks'),
            ],
          ),
          const SizedBox(height: 14),
          ValueListenableBuilder<List<TruckRecord>>(
            valueListenable: EcoWiseStore.trucks,
            builder: (context, allTrucks, _) {
              return ValueListenableBuilder<List<DriverAccountRecord>>(
                valueListenable: EcoWiseStore.drivers,
                builder: (context, allDrivers, _) {
                  if (_selectedTab == 0) {
                    final takenDriverIds = allTrucks
                        .where((t) => t.id != _editingTruckId)
                        .map((t) => t.driverId)
                        .toSet();
                    final availableDrivers = allDrivers
                        .where(
                          (d) =>
                              d.status == AccountApprovalStatus.approved &&
                              !takenDriverIds.contains(d.id),
                        )
                        .toList();

                    final driverDropdownValue = availableDrivers
                            .any((d) => d.id == _selectedDriverId)
                        ? _selectedDriverId
                        : null;

                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderTint),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _regNoController,
                              textCapitalization: TextCapitalization.characters,
                              onTapOutside: (_) =>
                                  FocusManager.instance.primaryFocus?.unfocus(),
                              decoration: InputDecoration(
                                labelText: 'Reg No (e.g. LB-0011) *',
                                filled: true,
                                fillColor: const Color(0xFFECECEC),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Required'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              key: ValueKey('model_$_selectedModel'),
                              initialValue: _selectedModel,
                              hint: const Text('Select Model'),
                              decoration: InputDecoration(
                                labelText: 'Model *',
                                filled: true,
                                fillColor: const Color(0xFFECECEC),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              items: kTruckModels
                                  .map(
                                    (model) => DropdownMenuItem<String>(
                                      value: model,
                                      child: Text(model),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _selectedModel = v),
                              validator: (v) =>
                                  (v == null || v.isEmpty) ? 'Required' : null,
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              key: ValueKey('drv_$driverDropdownValue'),
                              initialValue: driverDropdownValue,
                              hint: const Text('Select Available Driver'),
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: 'Assign Driver *',
                                filled: true,
                                fillColor: const Color(0xFFECECEC),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              items: availableDrivers
                                  .map(
                                    (driver) => DropdownMenuItem<String>(
                                      value: driver.id,
                                      child: Text(driver.fullName),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _selectedDriverId = v),
                              validator: (v) =>
                                  (v == null || v.isEmpty) ? 'Required' : null,
                            ),
                            if (availableDrivers.isEmpty) ...[
                              const SizedBox(height: 8),
                              const Text(
                                'All approved drivers are already assigned to trucks.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.redAccent,
                                ),
                              ),
                            ],
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                if (_editingTruckId != null) ...[
                                  Expanded(
                                    child: SizedBox(
                                      height: 46,
                                      child: OutlinedButton(
                                        onPressed: _resetForm,
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: primaryGreen,
                                          side: const BorderSide(
                                            color: primaryGreen,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                        ),
                                        child: const Text('Cancel'),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                ],
                                Expanded(
                                  flex: 2,
                                  child: SizedBox(
                                    height: 46,
                                    child: ElevatedButton(
                                      onPressed: availableDrivers.isEmpty
                                          ? null
                                          : () => _submit(availableDrivers),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: primaryYellow,
                                        foregroundColor: primaryGreen,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                      child: Text(
                                        _editingTruckId != null
                                            ? 'Save Changes'
                                            : 'Add Truck',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (allTrucks.isEmpty) {
                    return const EcoWiseEmptyStateCard(
                      icon: Icons.local_shipping_outlined,
                      title: 'No assigned trucks yet',
                      message: 'Add a truck and assign an approved driver.',
                    );
                  }

                  return Column(
                    children: List.generate(allTrucks.length, (index) {
                      final truck = allTrucks[index];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index == allTrucks.length - 1 ? 0 : 12,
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
                                    truck.regNo,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: primaryGreen,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: primaryYellow,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      truck.model,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: primaryGreen,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Assigned Driver: ${truck.driverName}',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Added: ${formatEcoWiseDate(truck.createdAt)}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () => _startEdit(truck),
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 17,
                                    ),
                                    label: const Text('Edit'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: primaryGreen,
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () => _confirmDelete(truck),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 17,
                                    ),
                                    label: const Text('Delete'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _tabPill(int index, String label) {
    const primaryGreen = EcoWiseSubscreenScaffold.primaryGreen;
    const primaryYellow = EcoWiseSubscreenScaffold.primaryYellow;
    final selected = _selectedTab == index;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTab = index),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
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
    );
  }
}
