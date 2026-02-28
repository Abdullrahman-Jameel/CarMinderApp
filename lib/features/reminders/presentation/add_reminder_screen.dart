import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:carminder/database/database.dart' as db;
import '../../home/providers/car_providers.dart';
import '../providers/reminder_providers.dart';

class AddReminderScreen extends ConsumerStatefulWidget {
  const AddReminderScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends ConsumerState<AddReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Senior Tip: Initialize controllers in declaration if they don't depend on context, 
  // but disposing them is mandatory.
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _mileageController = TextEditingController();
  final _dateController = TextEditingController(); // Controller for date ensures form consistency

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 90));
  String _selectedType = 'oil';

  final Map<String, String> _reminderTypes = {
    'oil': 'Oil Change',
    'tireRotation': 'Tire Rotation',
    'battery': 'Battery Check',
    'insurance': 'Insurance Renewal',
    'inspection': 'Vehicle Inspection',
    'custom': 'Custom',
  };

  @override
  void initState() {
    super.initState();
    _updateDateText();
    // Senior Tip: Pre-fill title based on default type
    _titleController.text = _reminderTypes[_selectedType]!;
  }

  void _updateDateText() {
    _dateController.text = DateFormat.yMMMd().format(_selectedDate);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _mileageController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _updateDateText();
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final selectedCar = ref.read(selectedCarProvider);
    if (selectedCar == null) return; // Should be handled by UI guard

    final reminder = db.Reminder(
      id: 0,
      carId: selectedCar.id,
      title: _titleController.text,
      description: _descController.text,
      type: _selectedType,
      reminderDate: _selectedDate,
      mileageThreshold: int.tryParse(_mileageController.text) ?? 0,
      isCompleted: false,
      isNotificationEnabled: true,
      createdAt: DateTime.now(),
    );

    ref.read(addReminderProvider(reminder));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final selectedCar = ref.watch(selectedCarProvider);

    if (selectedCar == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Add Reminder')),
        body: const Center(child: Text('Please select a car first.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Add Reminder')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                value: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Reminder Type',
                  border: OutlineInputBorder(),
                ),
                items: _reminderTypes.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedType = val;
                      // Senior Tip: Good UX helps the user by pre-filling
                      if (_titleController.text.isEmpty || _reminderTypes.values.contains(_titleController.text)) {
                        _titleController.text = _reminderTypes[val]!;
                      }
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder()),
                validator: (v) => v?.isEmpty == true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _mileageController,
                      decoration: const InputDecoration(labelText: 'Mileage (km)', border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                      validator: (v) => v?.isEmpty == true ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _dateController,
                      decoration: const InputDecoration(
                        labelText: 'Due Date', 
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      readOnly: true,
                      onTap: _pickDate,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Notes (Optional)', border: OutlineInputBorder()),
                maxLines: 3,
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: _submit,
                style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
                child: const Text('Create Reminder'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}