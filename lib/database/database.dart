import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'schema.dart';

part 'database.g.dart';

const String _dbFileName = 'carminder_db.sqlite';

@DriftDatabase(tables: [Cars, Services, Reminders])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // Car operations
  Future<int> insertCar(CarsCompanion car) => into(cars).insert(car);
  Future<bool> updateCar(CarsCompanion car) => update(cars).replace(car);
  Future<int> deleteCar(int id) =>
      (delete(cars)..where((t) => t.id.equals(id))).go();
  Future<List<Car>> getAllCars() => select(cars).get();
  Future<Car?> getCarById(int id) =>
      (select(cars)..where((t) => t.id.equals(id))).getSingleOrNull();

  // Service operations
  Future<int> insertService(ServicesCompanion service) =>
      into(services).insert(service);
  Future<bool> updateService(ServicesCompanion service) =>
      update(services).replace(service);
  Future<int> deleteService(int id) =>
      (delete(services)..where((t) => t.id.equals(id))).go();
  Future<List<Service>> getAllServices() => select(services).get();
  Future<List<Service>> getServicesByCarId(int carId) =>
      (select(services)..where((t) => t.carId.equals(carId))).get();
  Future<Service?> getServiceById(int id) =>
      (select(services)..where((t) => t.id.equals(id))).getSingleOrNull();

  // Reminder operations
  Future<int> insertReminder(RemindersCompanion reminder) =>
      into(reminders).insert(reminder);
  Future<bool> updateReminder(RemindersCompanion reminder) =>
      update(reminders).replace(reminder);
  Future<int> deleteReminder(int id) =>
      (delete(reminders)..where((t) => t.id.equals(id))).go();
  Future<List<Reminder>> getAllReminders() => select(reminders).get();
  Future<List<Reminder>> getRemindersByCarId(int carId) =>
      (select(reminders)..where((t) => t.carId.equals(carId))).get();
  Future<Reminder?> getReminderById(int id) =>
      (select(reminders)..where((t) => t.id.equals(id))).getSingleOrNull();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final newFile = File(p.join(docsDir.path, _dbFileName));

    // Best-effort migration: copy old temp DB to persistent location
    if (!newFile.existsSync()) {
      final oldFile =
          File(p.join(Directory.systemTemp.path, _dbFileName));
      if (oldFile.existsSync()) {
        try {
          oldFile.copySync(newFile.path);
          debugPrint('CarMinder: Migrated DB from temp to documents dir.');
        } catch (e) {
          debugPrint('CarMinder: Could not migrate old DB, starting fresh: $e');
        }
      }
    }

    return NativeDatabase.createInBackground(newFile);
  });
}
