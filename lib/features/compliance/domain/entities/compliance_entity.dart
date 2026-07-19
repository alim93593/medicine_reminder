import 'package:equatable/equatable.dart';

enum DoseStatus { taken, missed, skipped }

class ComplianceEntity extends Equatable {
  final String id;
  final String medicineId;
  final String medicineName;
  final int scheduledHour;
  final int scheduledMinute;
  final DateTime? takenAt;
  final DoseStatus status;
  final DateTime date;

  const ComplianceEntity({
    required this.id,
    required this.medicineId,
    required this.medicineName,
    required this.scheduledHour,
    required this.scheduledMinute,
    this.takenAt,
    required this.status,
    required this.date,
  });

  @override
  List<Object?> get props => [
    id,
    medicineId,
    medicineName,
    scheduledHour,
    scheduledMinute,
    takenAt,
    status,
    date,
  ];
}
