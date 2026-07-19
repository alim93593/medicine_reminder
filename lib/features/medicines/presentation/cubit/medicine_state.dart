import 'package:equatable/equatable.dart';
import 'package:medicine_reminder/features/medicines/domain/entities/medicine_entity.dart';

enum MedicineStatus { initial, loading, success, error }

class MedicineState extends Equatable {
  final MedicineStatus status;
  final List<MedicineEntity> medicines;
  final String? error;

  const MedicineState({
    this.status = MedicineStatus.initial,
    this.medicines = const [],
    this.error,
  });

  const MedicineState.initial() : this();
  const MedicineState.loading() : this(status: MedicineStatus.loading);
  const MedicineState.success(List<MedicineEntity> medicines)
      : this(status: MedicineStatus.success, medicines: medicines);
  const MedicineState.error(String error)
      : this(status: MedicineStatus.error, error: error);

  bool get isInitial => status == MedicineStatus.initial;
  bool get isLoading => status == MedicineStatus.loading;
  bool get isSuccess => status == MedicineStatus.success;
  bool get isError => status == MedicineStatus.error;

  MedicineState copyWith({
    MedicineStatus? status,
    List<MedicineEntity>? medicines,
    String? error,
  }) {
    return MedicineState(
      status: status ?? this.status,
      medicines: medicines ?? this.medicines,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, medicines, error];
}
