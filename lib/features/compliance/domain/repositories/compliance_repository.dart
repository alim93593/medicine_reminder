import 'package:dartz/dartz.dart';
import 'package:medicine_reminder/core/error/failure.dart';
import '../entities/compliance_entity.dart';

abstract class ComplianceRepository {
  Future<Either<Failure, ComplianceEntity>> recordDoseTaken({
    required String userId,
    required String medicineId,
    required String medicineName,
    required int scheduledHour,
    required int scheduledMinute,
    required DateTime scheduledDate,
  });

  Future<Either<Failure, List<ComplianceEntity>>> getComplianceByDate({
    required String userId,
    required DateTime date,
  });
}
