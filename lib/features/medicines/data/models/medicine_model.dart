import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:medicine_reminder/features/medicines/domain/entities/medicine_entity.dart';

class MedicineModel extends MedicineEntity {
  const MedicineModel({
    required super.id,
    required super.name,
    required super.dosage,
    required super.dosageUnit,
    required super.frequency,
    required super.reminderTimes,
    super.notes,
    required super.isActive,
    required super.createdAt,
    required super.updatedAt,
  });

  factory MedicineModel.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      return DateTime.parse(value as String);
    }

    return MedicineModel(
      id: json['id'] as String,
      name: json['name'] as String,
      dosage: json['dosage'] as String,
      dosageUnit: json['dosageUnit'] as String,
      frequency: _parseFrequency(json['frequency'] as String),
      reminderTimes: (json['reminderTimes'] as List<dynamic>?)
              ?.map((e) => ReminderTime(
                    hour: (e as Map<String, dynamic>)['hour'] as int,
                    minute: e['minute'] as int,
                  ))
              .toList() ??
          [],
      notes: json['notes'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: parseDate(json['createdAt']),
      updatedAt: parseDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'dosageUnit': dosageUnit,
      'frequency': frequency.name,
      'reminderTimes': reminderTimes
          .map((t) => {'hour': t.hour, 'minute': t.minute})
          .toList(),
      'notes': notes,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestoreJson() {
    return {
      ...toJson(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory MedicineModel.fromEntity(MedicineEntity entity) {
    return MedicineModel(
      id: entity.id,
      name: entity.name,
      dosage: entity.dosage,
      dosageUnit: entity.dosageUnit,
      frequency: entity.frequency,
      reminderTimes: entity.reminderTimes,
      notes: entity.notes,
      isActive: entity.isActive,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  static Frequency _parseFrequency(String value) {
    return Frequency.values.firstWhere(
      (f) => f.name == value,
      orElse: () => Frequency.daily,
    );
  }
}
