import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medicine_reminder/core/error/failure.dart';
import 'package:medicine_reminder/core/localization/locale_keys.dart';
import 'package:medicine_reminder/features/pharmacy/domain/entities/pharmacy_entity.dart';
import 'package:medicine_reminder/features/pharmacy/domain/usecases/add_pharmacy_usecase.dart';
import 'package:medicine_reminder/features/pharmacy/domain/usecases/delete_pharmacy_usecase.dart';
import 'package:medicine_reminder/features/pharmacy/domain/usecases/get_pharmacies_usecase.dart';
import 'package:medicine_reminder/features/pharmacy/domain/usecases/update_pharmacy_usecase.dart';
import 'pharmacy_state.dart';

class PharmacyCubit extends Cubit<PharmacyState> {
  final GetPharmaciesUseCase getPharmaciesUseCase;
  final AddPharmacyUseCase addPharmacyUseCase;
  final UpdatePharmacyUseCase updatePharmacyUseCase;
  final DeletePharmacyUseCase deletePharmacyUseCase;
  final String userId;

  PharmacyCubit({
    required this.userId,
    required this.getPharmaciesUseCase,
    required this.addPharmacyUseCase,
    required this.updatePharmacyUseCase,
    required this.deletePharmacyUseCase,
  }) : super(const PharmacyState.initial());

  Future<void> loadPharmacies() async {
    emit(const PharmacyState.loading());
    final result = await getPharmaciesUseCase(
      GetPharmaciesParams(userId: userId),
    );
    result.fold(
      (failure) => emit(PharmacyState.error(_mapFailureToKey(failure))),
      (pharmacies) => emit(PharmacyState.success(pharmacies)),
    );
  }

  Future<void> addPharmacy(PharmacyEntity pharmacy) async {
    emit(const PharmacyState.loading());
    final result = await addPharmacyUseCase(
      AddPharmacyParams(userId: userId, pharmacy: pharmacy),
    );
    result.fold(
      (failure) => emit(PharmacyState.error(_mapFailureToKey(failure))),
      (_) => loadPharmacies(),
    );
  }

  Future<void> updatePharmacy(PharmacyEntity pharmacy) async {
    emit(const PharmacyState.loading());
    final result = await updatePharmacyUseCase(
      UpdatePharmacyParams(userId: userId, pharmacy: pharmacy),
    );
    result.fold(
      (failure) => emit(PharmacyState.error(_mapFailureToKey(failure))),
      (_) => loadPharmacies(),
    );
  }

  Future<void> deletePharmacy(String pharmacyId) async {
    emit(const PharmacyState.loading());
    final result = await deletePharmacyUseCase(
      DeletePharmacyParams(userId: userId, pharmacyId: pharmacyId),
    );
    result.fold(
      (failure) => emit(PharmacyState.error(_mapFailureToKey(failure))),
      (_) => loadPharmacies(),
    );
  }

  String _mapFailureToKey(Failure failure) {
    final msg = failure.message.toLowerCase();
    if (msg.contains('network') ||
        msg.contains('connection') ||
        msg.contains('socket')) {
      return LocaleKeys.errorNetwork;
    }
    if (msg.contains('permission') ||
        msg.contains('server') ||
        msg.contains('internal')) {
      return LocaleKeys.errorServer;
    }
    return LocaleKeys.errorGeneric;
  }
}
