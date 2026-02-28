import 'package:equatable/equatable.dart';

class Service extends Equatable {
  final int? id;
  final int carId;
  final String serviceType; // e.g., "Oil Change", "Tire Rotation"
  final String description;
  final int mileage;
  final double partsPrice;
  final double labourPrice;
  final double totalPrice;
  final String? notes;
  final String? imagePath;
  final DateTime serviceDate;
  final DateTime createdAt;

  const Service({
    this.id,
    required this.carId,
    required this.serviceType,
    required this.description,
    required this.mileage,
    required this.partsPrice,
    required this.labourPrice,
    required this.totalPrice,
    this.notes,
    this.imagePath,
    required this.serviceDate,
    required this.createdAt,
  });

  Service copyWith({
    int? id,
    int? carId,
    String? serviceType,
    String? description,
    int? mileage,
    double? partsPrice,
    double? labourPrice,
    double? totalPrice,
    String? notes,
    String? imagePath,
    DateTime? serviceDate,
    DateTime? createdAt,
  }) {
    return Service(
      id: id ?? this.id,
      carId: carId ?? this.carId,
      serviceType: serviceType ?? this.serviceType,
      description: description ?? this.description,
      mileage: mileage ?? this.mileage,
      partsPrice: partsPrice ?? this.partsPrice,
      labourPrice: labourPrice ?? this.labourPrice,
      totalPrice: totalPrice ?? this.totalPrice,
      notes: notes ?? this.notes,
      imagePath: imagePath ?? this.imagePath,
      serviceDate: serviceDate ?? this.serviceDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        carId,
        serviceType,
        description,
        mileage,
        partsPrice,
        labourPrice,
        totalPrice,
        notes,
        imagePath,
        serviceDate,
        createdAt,
      ];
}
