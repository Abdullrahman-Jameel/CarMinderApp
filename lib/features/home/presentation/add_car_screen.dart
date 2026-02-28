import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:carminder/database/database.dart' as db;
import '../../home/providers/car_providers.dart';

class AddCarScreen extends ConsumerStatefulWidget {
  const AddCarScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AddCarScreen> createState() => _AddCarScreenState();
}

class _AddCarScreenState extends ConsumerState<AddCarScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController makeController;
  late TextEditingController modelController;
  late TextEditingController yearController;
  late TextEditingController licensePlateController;
  late TextEditingController colorController;
  late TextEditingController mileageController;

  @override
  void initState() {
    super.initState();
    makeController = TextEditingController();
    modelController = TextEditingController();
    yearController = TextEditingController();
    licensePlateController = TextEditingController();
    colorController = TextEditingController();
    mileageController = TextEditingController();
  }

  @override
  void dispose() {
    makeController.dispose();
    modelController.dispose();
    yearController.dispose();
    licensePlateController.dispose();
    colorController.dispose();
    mileageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Car'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextFormField(
                controller: makeController,
                decoration:
                    const InputDecoration(labelText: 'Make (e.g., Toyota)'),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Required' : null,
              ),
              TextFormField(
                controller: modelController,
                decoration:
                    const InputDecoration(labelText: 'Model (e.g., Camry)'),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Required' : null,
              ),
              TextFormField(
                controller: yearController,
                decoration: const InputDecoration(labelText: 'Year'),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Required' : null,
              ),
              TextFormField(
                controller: licensePlateController,
                decoration: const InputDecoration(labelText: 'License Plate'),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Required' : null,
              ),
              TextFormField(
                controller: colorController,
                decoration: const InputDecoration(labelText: 'Color'),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Required' : null,
              ),
              TextFormField(
                controller: mileageController,
                decoration: const InputDecoration(labelText: 'Current Mileage'),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final car = db.Car(
                      id: 0, // Auto-incremented by DB
                      make: makeController.text,
                      model: modelController.text,
                      year: yearController.text,
                      licensePlate: licensePlateController.text,
                      color: colorController.text,
                      currentMileage: int.parse(mileageController.text),
                      createdAt: DateTime.now(),
                    );

                    // Call provider to add car
                    ref.read(addCarProvider(car));

                    // Navigate back
                    context.pop();
                  }
                },
                child: const Text('Add Car'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
