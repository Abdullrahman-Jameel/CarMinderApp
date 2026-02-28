import 'package:equatable/equatable.dart';

enum ReminderType {
  oil,
  tireRotation,
  battery,
  insurance,
  inspection,
  custom,
}

class Reminder extends Equatable {
  final int? id;
  final int carId;
  final String title;
  final String description;
  final ReminderType type;
  final DateTime reminderDate;
  final int mileageThreshold; // reminder when car reaches this mileage
  final bool isCompleted;
  final bool isNotificationEnabled;
  final DateTime createdAt;

  const Reminder({
    this.id,
    required this.carId,
    required this.title,
    required this.description,
    required this.type,
    required this.reminderDate,
    required this.mileageThreshold,
    this.isCompleted = false,
    this.isNotificationEnabled = true,
    required this.createdAt,
  });

  Reminder copyWith({
    int? id,
    int? carId,
    String? title,
    String? description,
    ReminderType? type,
    DateTime? reminderDate,
    int? mileageThreshold,
    bool? isCompleted,
    bool? isNotificationEnabled,
    DateTime? createdAt,
  }) {
    return Reminder(
      id: id ?? this.id,
      carId: carId ?? this.carId,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      reminderDate: reminderDate ?? this.reminderDate,
      mileageThreshold: mileageThreshold ?? this.mileageThreshold,
      isCompleted: isCompleted ?? this.isCompleted,
      isNotificationEnabled:
          isNotificationEnabled ?? this.isNotificationEnabled,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        carId,
        title,
        description,
        type,
        reminderDate,
        mileageThreshold,
        isCompleted,
        isNotificationEnabled,
        createdAt,
      ];
}
