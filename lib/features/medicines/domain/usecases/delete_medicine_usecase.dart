import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:medicine_reminder/core/error/failure.dart';
import 'package:medicine_reminder/core/usecases/usecase.dart';
import '../repositories/medicine_repository.dart';

class DeleteMedicineParams extends Equatable {
  final String userId;
  final String medicineId;

  const DeleteMedicineParams({
    required this.userId,
    required this.medicineId,
  });

  @override
  List<Object?> get props => [userId, medicineId];
}

class DeleteMedicineUseCase extends UseCase<void, DeleteMedicineParams> {
  final MedicineRepository repository;

  DeleteMedicineUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(DeleteMedicineParams params) {
    return repository.deleteMedicine(params.userId, params.medicineId);
  }
}
