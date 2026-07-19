import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:medicine_reminder/core/error/failure.dart';
import 'package:medicine_reminder/core/usecases/usecase.dart';
import '../entities/medicine_entity.dart';
import '../repositories/medicine_repository.dart';

class GetMedicinesParams extends Equatable {
  final String userId;

  const GetMedicinesParams({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class GetMedicinesUseCase extends UseCase<List<MedicineEntity>, GetMedicinesParams> {
  final MedicineRepository repository;

  GetMedicinesUseCase(this.repository);

  @override
  Future<Either<Failure, List<MedicineEntity>>> call(GetMedicinesParams params) {
    return repository.getMedicines(params.userId);
  }
}
