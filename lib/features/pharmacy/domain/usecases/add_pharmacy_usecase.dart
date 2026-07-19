import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:medicine_reminder/core/error/failure.dart';
import 'package:medicine_reminder/core/usecases/usecase.dart';
import '../entities/pharmacy_entity.dart';
import '../repositories/pharmacy_repository.dart';

class AddPharmacyUseCase
    extends UseCase<PharmacyEntity, AddPharmacyParams> {
  final PharmacyRepository repository;

  AddPharmacyUseCase(this.repository);

  @override
  Future<Either<Failure, PharmacyEntity>> call(AddPharmacyParams params) {
    return repository.addPharmacy(params.userId, params.pharmacy);
  }
}

class AddPharmacyParams extends Equatable {
  final String userId;
  final PharmacyEntity pharmacy;

  const AddPharmacyParams({required this.userId, required this.pharmacy});

  @override
  List<Object?> get props => [userId, pharmacy];
}
