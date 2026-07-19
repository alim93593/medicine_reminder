import 'package:dartz/dartz.dart';
import 'package:medicine_reminder/core/error/failure.dart';
import 'package:medicine_reminder/core/services/logger_service.dart';
import 'package:medicine_reminder/features/medicines/domain/entities/medicine_entity.dart';
import 'package:medicine_reminder/features/medicines/domain/repositories/medicine_repository.dart';
import '../datasources/medicine_local_data_source.dart';
import '../datasources/medicine_remote_data_source.dart';
import '../models/medicine_model.dart';

class MedicineRepositoryImpl implements MedicineRepository {
  final MedicineRemoteDataSource remoteDataSource;
  final MedicineLocalDataSource localDataSource;
  final LoggerService _logger;

  MedicineRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required LoggerService logger,
  }) : _logger = logger;

  @override
  Future<Either<Failure, List<MedicineEntity>>> getMedicines(
    String userId,
  ) async {
    try {
      final models = await remoteDataSource.getMedicines(userId);
      await localDataSource.cacheMedicines(
        models.map((m) => m.toJson()).toList(),
      );
      return Right(models);
    } catch (e) {
      _logger.error('getMedicines failed', e);
      try {
        final cached = localDataSource.getCachedMedicines();
        if (cached != null && cached.isNotEmpty) {
          _logger.info('Falling back to cached medicines');
          return Right(
            cached
                .map((json) => MedicineModel.fromJson(json))
                .toList(),
          );
        }
      } catch (_) {}
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, MedicineEntity>> addMedicine(
    String userId,
    MedicineEntity medicine,
  ) async {
    try {
      final model = MedicineModel.fromEntity(medicine);
      final created = await remoteDataSource.addMedicine(userId, model);
      return Right(created);
    } catch (e) {
      _logger.error('addMedicine failed', e);
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, MedicineEntity>> updateMedicine(
    String userId,
    MedicineEntity medicine,
  ) async {
    try {
      final model = MedicineModel.fromEntity(medicine);
      final updated = await remoteDataSource.updateMedicine(userId, model);
      return Right(updated);
    } catch (e) {
      _logger.error('updateMedicine failed', e);
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMedicine(
    String userId,
    String medicineId,
  ) async {
    try {
      await remoteDataSource.deleteMedicine(userId, medicineId);
      return const Right(null);
    } catch (e) {
      _logger.error('deleteMedicine failed', e);
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> toggleMedicineActive(
    String userId,
    String medicineId,
    bool isActive,
  ) async {
    try {
      await remoteDataSource.toggleMedicineActive(userId, medicineId, isActive);
      return const Right(null);
    } catch (e) {
      _logger.error('toggleMedicineActive failed', e);
      return Left(ServerFailure(e.toString()));
    }
  }
}
