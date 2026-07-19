import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:medicine_reminder/core/error/failure.dart';
import 'package:medicine_reminder/core/usecases/usecase.dart';
import '../entities/pharmacy_entity.dart';
import '../repositories/pharmacy_repository.dart';

class UpdatePharmacyUseCase
    extends UseCase<PharmacyEntity, UpdatePharmacyParams> {
  final PharmacyRepository repository;

  UpdatePharmacyUseCase(this.repository);

  @override
  Future<Either<Failure, PharmacyEntity>> call(UpdatePharmacyParams params) {
    return repository.updatePharmacy(params.userId, params.pharmacy);
  }
}

class UpdatePharmacyParams extends Equatable {
  final String userId;
  final PharmacyEntity pharmacy;

  const UpdatePharmacyParams({required this.userId, required this.pharmacy});

  @override
  List<Object?> get props => [userId, pharmacy];
}
