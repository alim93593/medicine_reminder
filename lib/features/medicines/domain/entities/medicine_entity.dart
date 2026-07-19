import 'package:equatable/equatable.dart';

enum Frequency { daily, weekly, asNeeded }

class MedicineEntity extends Equatable {
  final String id;
  final String name;
  final String dosage;
  final String dosageUnit;
  final Frequency frequency;
  final List<ReminderTime> reminderTimes;
  final String? notes;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MedicineEntity({
    required this.id,
    required this.name,
    required this.dosage,
    required this.dosageUnit,
    required this.frequency,
    required this.reminderTimes,
    this.notes,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    dosage,
    dosageUnit,
    frequency,
    reminderTimes,
    notes,
    isActive,
    createdAt,
    updatedAt,
  ];
}

class ReminderTime extends Equatable {
  final int hour;
  final int minute;

  const ReminderTime({required this.hour, required this.minute});

  @override
  List<Object?> get props => [hour, minute];
}
