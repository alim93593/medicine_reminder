import 'package:dartz/dartz.dart';
import 'package:medicine_reminder/core/error/failure.dart';
import '../entities/medicine_entity.dart';

abstract class MedicineRepository {
  Future<Either<Failure, List<MedicineEntity>>> getMedicines(String userId);
  Future<Either<Failure, MedicineEntity>> addMedicine(
    String userId,
    MedicineEntity medicine,
  );
  Future<Either<Failure, MedicineEntity>> updateMedicine(
    String userId,
    MedicineEntity medicine,
  );
  Future<Either<Failure, void>> deleteMedicine(
    String userId,
    String medicineId,
  );
  Future<Either<Failure, void>> toggleMedicineActive(
    String userId,
    String medicineId,
    bool isActive,
  );
}
