import 'package:drift/drift.dart';

// Define tables
class Cars extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get make => text()();
  TextColumn get model => text()();
  TextColumn get year => text()();
  TextColumn get licensePlate => text().unique()();
  TextColumn get color => text()();
  IntColumn get currentMileage => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Services extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get carId => integer().references(Cars, #id)();
  TextColumn get serviceType => text()(); // e.g., "Oil Change"
  TextColumn get description => text()();
  IntColumn get mileage => integer()();
  RealColumn get partsPrice => real().withDefault(const Constant(0.0))();
  RealColumn get labourPrice => real().withDefault(const Constant(0.0))();
  RealColumn get totalPrice => real().withDefault(const Constant(0.0))();
  TextColumn get notes => text().nullable()();
  TextColumn get imagePath => text().nullable()();
  DateTimeColumn get serviceDate => dateTime()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Reminders extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get carId => integer().references(Cars, #id)();
  TextColumn get title => text()();
  TextColumn get description => text()();
  TextColumn get type => text()(); // oil, tireRotation, etc.
  DateTimeColumn get reminderDate => dateTime()();
  IntColumn get mileageThreshold => integer()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  BoolColumn get isNotificationEnabled =>
      boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
