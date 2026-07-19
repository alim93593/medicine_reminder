import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:medicine_reminder/core/error/failure.dart';
import 'package:medicine_reminder/core/usecases/usecase.dart';
import '../repositories/medicine_repository.dart';

class ToggleMedicineActiveParams extends Equatable {
  final String userId;
  final String medicineId;
  final bool isActive;

  const ToggleMedicineActiveParams({
    required this.userId,
    required this.medicineId,
    required this.isActive,
  });

  @override
  List<Object?> get props => [userId, medicineId, isActive];
}

class ToggleMedicineActiveUseCase extends UseCase<void, ToggleMedicineActiveParams> {
  final MedicineRepository repository;

  ToggleMedicineActiveUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(ToggleMedicineActiveParams params) {
    return repository.toggleMedicineActive(
      params.userId,
      params.medicineId,
      params.isActive,
    );
  }
}
