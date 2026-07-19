import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:medicine_reminder/features/compliance/domain/entities/compliance_entity.dart';

class ComplianceModel extends ComplianceEntity {
  const ComplianceModel({
    required super.id,
    required super.medicineId,
    required super.medicineName,
    required super.scheduledHour,
    required super.scheduledMinute,
    super.takenAt,
    required super.status,
    required super.date,
  });

  factory ComplianceModel.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      return DateTime.parse(value as String);
    }

    return ComplianceModel(
      id: json['id'] as String,
      medicineId: json['medicineId'] as String,
      medicineName: json['medicineName'] as String,
      scheduledHour: json['scheduledHour'] as int,
      scheduledMinute: json['scheduledMinute'] as int,
      takenAt: json['takenAt'] != null ? parseDate(json['takenAt']) : null,
      status: _parseStatus(json['status'] as String),
      date: parseDate(json['date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'medicineId': medicineId,
      'medicineName': medicineName,
      'scheduledHour': scheduledHour,
      'scheduledMinute': scheduledMinute,
      'takenAt': takenAt?.toIso8601String(),
      'status': status.name,
      'date': date.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestoreJson() {
    return {
      ...toJson(),
      'takenAt': takenAt != null ? Timestamp.fromDate(takenAt!) : null,
      'date': Timestamp.fromDate(date),
    };
  }

  factory ComplianceModel.fromEntity(ComplianceEntity entity) {
    return ComplianceModel(
      id: entity.id,
      medicineId: entity.medicineId,
      medicineName: entity.medicineName,
      scheduledHour: entity.scheduledHour,
      scheduledMinute: entity.scheduledMinute,
      takenAt: entity.takenAt,
      status: entity.status,
      date: entity.date,
    );
  }

  static DoseStatus _parseStatus(String value) {
    return DoseStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => DoseStatus.missed,
    );
  }
}
