import 'package:dartz/dartz.dart';
import 'package:medicine_reminder/core/error/failure.dart';
import '../entities/pharmacy_entity.dart';

abstract class PharmacyRepository {
  Future<Either<Failure, List<PharmacyEntity>>> getPharmacies(String userId);
  Future<Either<Failure, PharmacyEntity>> addPharmacy(
    String userId,
    PharmacyEntity pharmacy,
  );
  Future<Either<Failure, PharmacyEntity>> updatePharmacy(
    String userId,
    PharmacyEntity pharmacy,
  );
  Future<Either<Failure, void>> deletePharmacy(
    String userId,
    String pharmacyId,
  );
}
