import 'package:equatable/equatable.dart';

class Car extends Equatable {
  final int? id;
  final String make;
  final String model;
  final String year;
  final String licensePlate;
  final String color;
  final int currentMileage;
  final DateTime createdAt;

  const Car({
    this.id,
    required this.make,
    required this.model,
    required this.year,
    required this.licensePlate,
    required this.color,
    required this.currentMileage,
    required this.createdAt,
  });

  Car copyWith({
    int? id,
    String? make,
    String? model,
    String? year,
    String? licensePlate,
    String? color,
    int? currentMileage,
    DateTime? createdAt,
  }) {
    return Car(
      id: id ?? this.id,
      make: make ?? this.make,
      model: model ?? this.model,
      year: year ?? this.year,
      licensePlate: licensePlate ?? this.licensePlate,
      color: color ?? this.color,
      currentMileage: currentMileage ?? this.currentMileage,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        make,
        model,
        year,
        licensePlate,
        color,
        currentMileage,
        createdAt,
      ];
}
