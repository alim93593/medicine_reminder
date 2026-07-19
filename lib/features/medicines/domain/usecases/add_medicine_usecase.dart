import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:medicine_reminder/core/error/failure.dart';
import 'package:medicine_reminder/core/usecases/usecase.dart';
import '../entities/medicine_entity.dart';
import '../repositories/medicine_repository.dart';

class AddMedicineParams extends Equatable {
  final String userId;
  final MedicineEntity medicine;

  const AddMedicineParams({required this.userId, required this.medicine});

  @override
  List<Object?> get props => [userId, medicine];
}

class AddMedicineUseCase extends UseCase<MedicineEntity, AddMedicineParams> {
  final MedicineRepository repository;

  AddMedicineUseCase(this.repository);

  @override
  Future<Either<Failure, MedicineEntity>> call(AddMedicineParams params) {
    return repository.addMedicine(params.userId, params.medicine);
  }
}
