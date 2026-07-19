import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:medicine_reminder/core/error/failure.dart';
import 'package:medicine_reminder/core/usecases/usecase.dart';
import '../entities/compliance_entity.dart';
import '../repositories/compliance_repository.dart';

class RecordDoseParams extends Equatable {
  final String userId;
  final String medicineId;
  final String medicineName;
  final int scheduledHour;
  final int scheduledMinute;
  final DateTime scheduledDate;

  const RecordDoseParams({
    required this.userId,
    required this.medicineId,
    required this.medicineName,
    required this.scheduledHour,
    required this.scheduledMinute,
    required this.scheduledDate,
  });

  @override
  List<Object?> get props => [
    userId,
    medicineId,
    medicineName,
    scheduledHour,
    scheduledMinute,
    scheduledDate,
  ];
}

class RecordDoseUseCase
    implements UseCase<ComplianceEntity, RecordDoseParams> {
  final ComplianceRepository repository;

  RecordDoseUseCase(this.repository);

  @override
  Future<Either<Failure, ComplianceEntity>> call(RecordDoseParams params) {
    return repository.recordDoseTaken(
      userId: params.userId,
      medicineId: params.medicineId,
      medicineName: params.medicineName,
      scheduledHour: params.scheduledHour,
      scheduledMinute: params.scheduledMinute,
      scheduledDate: params.scheduledDate,
    );
  }
}
