import 'package:dartz/dartz.dart';
import 'package:medicine_reminder/core/error/failure.dart';
import 'package:medicine_reminder/core/services/logger_service.dart';
import 'package:medicine_reminder/features/compliance/domain/entities/compliance_entity.dart';
import 'package:medicine_reminder/features/compliance/domain/repositories/compliance_repository.dart';
import '../datasources/compliance_remote_data_source.dart';
import '../models/compliance_model.dart';

class ComplianceRepositoryImpl implements ComplianceRepository {
  final ComplianceRemoteDataSource remoteDataSource;
  final LoggerService _logger;

  ComplianceRepositoryImpl({
    required this.remoteDataSource,
    required LoggerService logger,
  }) : _logger = logger;

  @override
  Future<Either<Failure, ComplianceEntity>> recordDoseTaken({
    required String userId,
    required String medicineId,
    required String medicineName,
    required int scheduledHour,
    required int scheduledMinute,
    required DateTime scheduledDate,
  }) async {
    try {
      final now = DateTime.now();
      final date = DateTime(scheduledDate.year, scheduledDate.month, scheduledDate.day);
      final model = ComplianceModel(
        id: '',
        medicineId: medicineId,
        medicineName: medicineName,
        scheduledHour: scheduledHour,
        scheduledMinute: scheduledMinute,
        takenAt: now,
        status: DoseStatus.taken,
        date: date,
      );
      final created = await remoteDataSource.recordDoseTaken(userId, model);
      return Right(created);
    } catch (e) {
      _logger.error('recordDoseTaken failed', e);
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ComplianceEntity>>> getComplianceByDate({
    required String userId,
    required DateTime date,
  }) async {
    try {
      final models = await remoteDataSource.getComplianceByDate(userId, date);
      return Right(models);
    } catch (e) {
      _logger.error('getComplianceByDate failed', e);
      return Left(ServerFailure(e.toString()));
    }
  }
}
