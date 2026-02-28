import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import 'package:carminder/core/services/notification_service.dart';
import 'package:carminder/database/database.dart' as db;
import 'package:carminder/main.dart';

bool _shouldScheduleReminder(db.Reminder reminder) {
  return reminder.isNotificationEnabled &&
      !reminder.isCompleted &&
      reminder.reminderDate.isAfter(DateTime.now());
}

Future<void> _syncReminderNotification(
  NotificationService notificationService,
  db.Reminder reminder,
) async {
  await notificationService.cancelNotification(reminder.id);

  if (_shouldScheduleReminder(reminder)) {
    await notificationService.scheduleReminderNotification(
      id: reminder.id,
      title: reminder.title,
      body: reminder.description.isNotEmpty
          ? reminder.description
          : 'Maintenance reminder due',
      scheduledAt: reminder.reminderDate,
    );
  }
}

// Get all reminders
final allRemindersProvider = FutureProvider<List<db.Reminder>>((ref) async {
  final database = ref.watch(databaseProvider);
  return database.getAllReminders();
});

// Get reminders for a specific car
final remindersByCarProvider =
    FutureProvider.family<List<db.Reminder>, int>((ref, carId) async {
  final database = ref.watch(databaseProvider);
  return database.getRemindersByCarId(carId);
});

// Get pending reminders (not completed)
final pendingRemindersProvider =
    FutureProvider.family<List<db.Reminder>, int>((ref, carId) async {
  final database = ref.watch(databaseProvider);
  final reminders = await database.getRemindersByCarId(carId);
  return reminders.where((r) => !r.isCompleted).toList();
});

// Add new reminder
final addReminderProvider =
    FutureProvider.family<void, db.Reminder>((ref, reminder) async {
  final database = ref.watch(databaseProvider);
  final notificationService = ref.watch(notificationServiceProvider);

  final companion = db.RemindersCompanion(
    carId: Value(reminder.carId),
    title: Value(reminder.title),
    description: Value(reminder.description),
    type: Value(reminder.type.toString()),
    reminderDate: Value(reminder.reminderDate),
    mileageThreshold: Value(reminder.mileageThreshold),
    isCompleted: Value(reminder.isCompleted),
    isNotificationEnabled: Value(reminder.isNotificationEnabled),
    createdAt: Value(reminder.createdAt),
  );

  final insertedId = await database.insertReminder(companion);
  final reminderWithId = reminder.copyWith(id: insertedId);
  await _syncReminderNotification(notificationService, reminderWithId);

  // Invalidate providers
  ref.invalidate(allRemindersProvider);
  ref.invalidate(remindersByCarProvider);
  ref.invalidate(pendingRemindersProvider);
});

// Update reminder
final updateReminderProvider =
    FutureProvider.family<void, db.Reminder>((ref, reminder) async {
  final database = ref.watch(databaseProvider);
  final notificationService = ref.watch(notificationServiceProvider);

  final companion = db.RemindersCompanion(
    id: Value(reminder.id),
    carId: Value(reminder.carId),
    title: Value(reminder.title),
    description: Value(reminder.description),
    type: Value(reminder.type.toString()),
    reminderDate: Value(reminder.reminderDate),
    mileageThreshold: Value(reminder.mileageThreshold),
    isCompleted: Value(reminder.isCompleted),
    isNotificationEnabled: Value(reminder.isNotificationEnabled),
    createdAt: Value(reminder.createdAt),
  );

  await database.updateReminder(companion);
  await _syncReminderNotification(notificationService, reminder);

  // Invalidate providers
  ref.invalidate(allRemindersProvider);
  ref.invalidate(remindersByCarProvider);
  ref.invalidate(pendingRemindersProvider);
});

// Delete reminder
final deleteReminderProvider =
    FutureProvider.family<void, int>((ref, reminderId) async {
  final database = ref.watch(databaseProvider);
  final notificationService = ref.watch(notificationServiceProvider);
  await notificationService.cancelNotification(reminderId);
  await database.deleteReminder(reminderId);

  // Invalidate providers
  ref.invalidate(allRemindersProvider);
  ref.invalidate(remindersByCarProvider);
  ref.invalidate(pendingRemindersProvider);
});
