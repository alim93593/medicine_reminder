import 'package:equatable/equatable.dart';
import 'package:medicine_reminder/features/pharmacy/domain/entities/pharmacy_entity.dart';

enum PharmacyStatus { initial, loading, success, error }

class PharmacyState extends Equatable {
  final PharmacyStatus status;
  final List<PharmacyEntity> pharmacies;
  final String? error;

  const PharmacyState({
    this.status = PharmacyStatus.initial,
    this.pharmacies = const [],
    this.error,
  });

  const PharmacyState.initial() : this();
  const PharmacyState.loading() : this(status: PharmacyStatus.loading);
  const PharmacyState.success(List<PharmacyEntity> pharmacies)
      : this(status: PharmacyStatus.success, pharmacies: pharmacies);
  const PharmacyState.error(String error)
      : this(status: PharmacyStatus.error, error: error);

  bool get isInitial => status == PharmacyStatus.initial;
  bool get isLoading => status == PharmacyStatus.loading;
  bool get isSuccess => status == PharmacyStatus.success;
  bool get isError => status == PharmacyStatus.error;

  PharmacyState copyWith({
    PharmacyStatus? status,
    List<PharmacyEntity>? pharmacies,
    String? error,
  }) {
    return PharmacyState(
      status: status ?? this.status,
      pharmacies: pharmacies ?? this.pharmacies,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, pharmacies, error];
}
