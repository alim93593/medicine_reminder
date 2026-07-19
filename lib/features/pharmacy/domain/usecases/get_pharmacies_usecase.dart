import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:medicine_reminder/core/error/failure.dart';
import 'package:medicine_reminder/core/usecases/usecase.dart';
import '../entities/pharmacy_entity.dart';
import '../repositories/pharmacy_repository.dart';

class GetPharmaciesUseCase
    extends UseCase<List<PharmacyEntity>, GetPharmaciesParams> {
  final PharmacyRepository repository;

  GetPharmaciesUseCase(this.repository);

  @override
  Future<Either<Failure, List<PharmacyEntity>>> call(
    GetPharmaciesParams params,
  ) {
    return repository.getPharmacies(params.userId);
  }
}

class GetPharmaciesParams extends Equatable {
  final String userId;

  const GetPharmaciesParams({required this.userId});

  @override
  List<Object?> get props => [userId];
}
