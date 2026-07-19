import 'package:dartz/dartz.dart';
import 'package:medicine_reminder/core/error/failure.dart';
import 'package:medicine_reminder/core/services/logger_service.dart';
import 'package:medicine_reminder/features/pharmacy/domain/entities/pharmacy_entity.dart';
import 'package:medicine_reminder/features/pharmacy/domain/repositories/pharmacy_repository.dart';
import '../datasources/pharmacy_remote_data_source.dart';
import '../models/pharmacy_model.dart';

class PharmacyRepositoryImpl implements PharmacyRepository {
  final PharmacyRemoteDataSource remoteDataSource;
  final LoggerService _logger;

  PharmacyRepositoryImpl({
    required this.remoteDataSource,
    required LoggerService logger,
  }) : _logger = logger;

  @override
  Future<Either<Failure, List<PharmacyEntity>>> getPharmacies(
    String userId,
  ) async {
    try {
      final models = await remoteDataSource.getPharmacies(userId);
      return Right(models);
    } catch (e) {
      _logger.error('getPharmacies failed', e);
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PharmacyEntity>> addPharmacy(
    String userId,
    PharmacyEntity pharmacy,
  ) async {
    try {
      final model = PharmacyModel.fromEntity(pharmacy);
      final created = await remoteDataSource.addPharmacy(userId, model);
      return Right(created);
    } catch (e) {
      _logger.error('addPharmacy failed', e);
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PharmacyEntity>> updatePharmacy(
    String userId,
    PharmacyEntity pharmacy,
  ) async {
    try {
      final model = PharmacyModel.fromEntity(pharmacy);
      final updated = await remoteDataSource.updatePharmacy(userId, model);
      return Right(updated);
    } catch (e) {
      _logger.error('updatePharmacy failed', e);
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deletePharmacy(
    String userId,
    String pharmacyId,
  ) async {
    try {
      await remoteDataSource.deletePharmacy(userId, pharmacyId);
      return const Right(null);
    } catch (e) {
      _logger.error('deletePharmacy failed', e);
      return Left(ServerFailure(e.toString()));
    }
  }
}
