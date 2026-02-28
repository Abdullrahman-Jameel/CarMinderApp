import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import 'package:carminder/database/database.dart' as db;
import 'package:carminder/main.dart';

// Get all services
final allServicesProvider = FutureProvider<List<db.Service>>((ref) async {
  final database = ref.watch(databaseProvider);
  return database.getAllServices();
});

// Get services for a specific car
final servicesByCarProvider =
    FutureProvider.family<List<db.Service>, int>((ref, carId) async {
  final database = ref.watch(databaseProvider);
  return database.getServicesByCarId(carId);
});

// Add new service
final addServiceProvider =
    FutureProvider.family<void, db.Service>((ref, service) async {
  final database = ref.watch(databaseProvider);

  final companion = db.ServicesCompanion(
    carId: Value(service.carId),
    serviceType: Value(service.serviceType),
    description: Value(service.description),
    mileage: Value(service.mileage),
    partsPrice: Value(service.partsPrice),
    labourPrice: Value(service.labourPrice),
    totalPrice: Value(service.totalPrice),
    notes: Value(service.notes),
    imagePath: Value(service.imagePath),
    serviceDate: Value(service.serviceDate),
    createdAt: Value(service.createdAt),
  );

  await database.insertService(companion);

  // Invalidate all relevant providers
  ref.invalidate(allServicesProvider);
  ref.invalidate(servicesByCarProvider);
});

// Update existing service
final updateServiceProvider =
    FutureProvider.family<void, db.Service>((ref, service) async {
  final database = ref.watch(databaseProvider);

  final companion = db.ServicesCompanion(
    id: Value(service.id),
    carId: Value(service.carId),
    serviceType: Value(service.serviceType),
    description: Value(service.description),
    mileage: Value(service.mileage),
    partsPrice: Value(service.partsPrice),
    labourPrice: Value(service.labourPrice),
    totalPrice: Value(service.totalPrice),
    notes: Value(service.notes),
    imagePath: Value(service.imagePath),
    serviceDate: Value(service.serviceDate),
    createdAt: Value(service.createdAt),
  );

  await database.updateService(companion);

  // Invalidate providers
  ref.invalidate(allServicesProvider);
  ref.invalidate(servicesByCarProvider);
});

// Delete service
final deleteServiceProvider =
    FutureProvider.family<void, int>((ref, serviceId) async {
  final database = ref.watch(databaseProvider);
  await database.deleteService(serviceId);

  // Invalidate providers
  ref.invalidate(allServicesProvider);
  ref.invalidate(servicesByCarProvider);
});
