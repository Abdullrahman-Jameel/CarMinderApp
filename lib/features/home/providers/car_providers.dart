import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import 'package:carminder/database/database.dart' as db;
import 'package:carminder/main.dart';

// State for cars list (using database Car type directly)
final carsProvider = FutureProvider<List<db.Car>>((ref) async {
  final database = ref.watch(databaseProvider);
  return database.getAllCars();
});

// State for selected car
final selectedCarProvider = StateProvider<db.Car?>((ref) => null);

// Provider to add a new car
final addCarProvider = FutureProvider.family<void, db.Car>((ref, car) async {
  final database = ref.watch(databaseProvider);
  final companion = db.CarsCompanion(
    make: Value(car.make),
    model: Value(car.model),
    year: Value(car.year),
    licensePlate: Value(car.licensePlate),
    color: Value(car.color),
    currentMileage: Value(car.currentMileage),
    createdAt: Value(car.createdAt),
  );
  await database.insertCar(companion);

  // Invalidate cars list to refresh
  ref.invalidate(carsProvider);
});

// Provider to delete a car
final deleteCarProvider = FutureProvider.family<void, int>((ref, carId) async {
  final database = ref.watch(databaseProvider);
  await database.deleteCar(carId);

  // Invalidate cars list
  ref.invalidate(carsProvider);

  // Clear selected car if it was deleted
  ref.watch(selectedCarProvider.notifier).state = null;
});

// Provider to update car mileage
final updateCarMileageProvider =
    FutureProvider.family<void, (int, int)>((ref, args) async {
  final (carId, newMileage) = args;
  final database = ref.watch(databaseProvider);

  final car = await database.getCarById(carId);
  if (car != null) {
    final updated = car.copyWith(currentMileage: newMileage);
    final companion = db.CarsCompanion(
      id: Value(updated.id),
      make: Value(updated.make),
      model: Value(updated.model),
      year: Value(updated.year),
      licensePlate: Value(updated.licensePlate),
      color: Value(updated.color),
      currentMileage: Value(updated.currentMileage),
      createdAt: Value(updated.createdAt),
    );
    await database.updateCar(companion);

    // Invalidate to refresh
    ref.invalidate(carsProvider);

    // Update selected car if it's the one being updated
    if (ref.watch(selectedCarProvider)?.id == carId) {
      ref.watch(selectedCarProvider.notifier).state = updated;
    }
  }
});
