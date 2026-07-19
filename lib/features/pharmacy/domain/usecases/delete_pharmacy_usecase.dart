import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:medicine_reminder/core/error/failure.dart';
import 'package:medicine_reminder/core/usecases/usecase.dart';
import '../repositories/pharmacy_repository.dart';

class DeletePharmacyUseCase extends UseCase<void, DeletePharmacyParams> {
  final PharmacyRepository repository;

  DeletePharmacyUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(DeletePharmacyParams params) {
    return repository.deletePharmacy(params.userId, params.pharmacyId);
  }
}

class DeletePharmacyParams extends Equatable {
  final String userId;
  final String pharmacyId;

  const DeletePharmacyParams({
    required this.userId,
    required this.pharmacyId,
  });

  @override
  List<Object?> get props => [userId, pharmacyId];
}
