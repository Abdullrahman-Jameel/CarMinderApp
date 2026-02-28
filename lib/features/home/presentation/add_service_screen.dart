import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:carminder/database/database.dart' as db;
import '../../home/providers/service_providers.dart';
import '../../home/providers/car_providers.dart';

class AddServiceScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? initialData;

  const AddServiceScreen({Key? key, this.initialData}) : super(key: key);

  @override
  ConsumerState<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends ConsumerState<AddServiceScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController serviceTypeController;
  late TextEditingController descriptionController;
  late TextEditingController mileageController;
  late TextEditingController costController; // Total cost
  late TextEditingController partsCostController;
  late TextEditingController laborCostController;
  late TextEditingController notesController;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    final data = widget.initialData ?? {};
    
    serviceTypeController = TextEditingController(text: data['serviceType'] ?? '');
    descriptionController = TextEditingController(); // Description is usually auto-generated or manual
    mileageController = TextEditingController(text: data['mileage'] ?? '');
    costController = TextEditingController();
    partsCostController = TextEditingController(text: data['partsCost'] ?? '');
    laborCostController = TextEditingController(text: data['labourCost'] ?? '');
    notesController = TextEditingController(text: data['notes'] ?? '');
    
    if (data['date'] != null) {
      try {
        _selectedDate = DateTime.parse(data['date']);
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    serviceTypeController.dispose();
    descriptionController.dispose();
    mileageController.dispose();
    costController.dispose();
    partsCostController.dispose();
    laborCostController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Try to get selected car, or fallback to the first car in the list
    final selectedCarState = ref.watch(selectedCarProvider);
    final carsAsync = ref.watch(carsProvider);
    
    final selectedCar = selectedCarState ?? carsAsync.valueOrNull?.firstOrNull;

    if (selectedCar == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Add Service')),
        body: const Center(child: Text('Please add a car first.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Service Record'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextFormField(
                controller: serviceTypeController,
                decoration: const InputDecoration(
                    labelText: 'Service Type (e.g. Oil Change)'),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Required' : null,
              ),
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(
                    labelText: 'Description (e.g. 5W-30 Synthetic)'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: mileageController,
                      decoration: const InputDecoration(labelText: 'Mileage'),
                      keyboardType: TextInputType.number,
                      validator: (value) =>
                          value?.isEmpty ?? true ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectDate(context),
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'Date'),
                        child: Text(
                          DateFormat.yMMMd().format(_selectedDate),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Costs',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: partsCostController,
                      decoration:
                          const InputDecoration(labelText: 'Parts (\$)'),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: laborCostController,
                      decoration:
                          const InputDecoration(labelText: 'Labor (\$)'),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: notesController,
                decoration: const InputDecoration(labelText: 'Notes'),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final parts =
                        double.tryParse(partsCostController.text) ?? 0.0;
                    final labor =
                        double.tryParse(laborCostController.text) ?? 0.0;
                    final total = parts + labor;

                    final service = db.Service(
                      id: 0, // Auto-generated
                      carId: selectedCar.id,
                      serviceType: serviceTypeController.text,
                      description: descriptionController.text.isEmpty
                          ? 'Routine Maintenance'
                          : descriptionController.text,
                      mileage: int.parse(mileageController.text),
                      partsPrice: parts,
                      labourPrice: labor,
                      totalPrice: total,
                      notes: notesController.text,
                      imagePath: null,
                      serviceDate: _selectedDate,
                      createdAt: DateTime.now(),
                    );

                    ref.read(addServiceProvider(service));
                    context.pop();
                  }
                },
                child: const Text('Save Record'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
