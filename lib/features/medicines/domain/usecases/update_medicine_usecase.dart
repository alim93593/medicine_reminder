import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:medicine_reminder/core/error/failure.dart';
import 'package:medicine_reminder/core/usecases/usecase.dart';
import '../entities/medicine_entity.dart';
import '../repositories/medicine_repository.dart';

class UpdateMedicineParams extends Equatable {
  final String userId;
  final MedicineEntity medicine;

  const UpdateMedicineParams({required this.userId, required this.medicine});

  @override
  List<Object?> get props => [userId, medicine];
}

class UpdateMedicineUseCase extends UseCase<MedicineEntity, UpdateMedicineParams> {
  final MedicineRepository repository;

  UpdateMedicineUseCase(this.repository);

  @override
  Future<Either<Failure, MedicineEntity>> call(UpdateMedicineParams params) {
    return repository.updateMedicine(params.userId, params.medicine);
  }
}
