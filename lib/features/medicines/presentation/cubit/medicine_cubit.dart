import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medicine_reminder/core/error/failure.dart';
import 'package:medicine_reminder/core/localization/locale_keys.dart';
import 'package:medicine_reminder/core/services/notification_service.dart';
import 'package:medicine_reminder/features/compliance/domain/usecases/record_dose_usecase.dart';
import 'package:medicine_reminder/features/medicines/domain/entities/medicine_entity.dart';
import 'package:medicine_reminder/features/medicines/domain/usecases/add_medicine_usecase.dart';
import 'package:medicine_reminder/features/medicines/domain/usecases/delete_medicine_usecase.dart';
import 'package:medicine_reminder/features/medicines/domain/usecases/get_medicines_usecase.dart';
import 'package:medicine_reminder/features/medicines/domain/usecases/toggle_medicine_active_usecase.dart';
import 'package:medicine_reminder/features/medicines/domain/usecases/update_medicine_usecase.dart';
import 'medicine_state.dart';

class MedicineCubit extends Cubit<MedicineState> {
  final GetMedicinesUseCase getMedicinesUseCase;
  final AddMedicineUseCase addMedicineUseCase;
  final UpdateMedicineUseCase updateMedicineUseCase;
  final DeleteMedicineUseCase deleteMedicineUseCase;
  final ToggleMedicineActiveUseCase toggleMedicineActiveUseCase;
  final RecordDoseUseCase recordDoseUseCase;
  final String userId;

  MedicineCubit({
    required this.userId,
    required this.getMedicinesUseCase,
    required this.addMedicineUseCase,
    required this.updateMedicineUseCase,
    required this.deleteMedicineUseCase,
    required this.toggleMedicineActiveUseCase,
    required this.recordDoseUseCase,
  }) : super(const MedicineState.initial());

  Future<void> loadMedicines() async {
    final start = DateTime.now();
    emit(const MedicineState.loading());
    final result = await getMedicinesUseCase(
      GetMedicinesParams(userId: userId),
    );
    final elapsed = DateTime.now().difference(start);
    if (elapsed < const Duration(milliseconds: 500)) {
      await Future.delayed(const Duration(milliseconds: 500) - elapsed);
    }
    result.fold(
      (failure) => emit(MedicineState.error(_mapFailureToKey(failure))),
      (medicines) {
        _scheduleMedicinesNotifications(medicines);
        emit(MedicineState.success(medicines));
      },
    );
  }

  void _scheduleMedicinesNotifications(List<MedicineEntity> medicines) {
    NotificationService.cancelAll();
    if (!NotificationService.doseRemindersEnabled) return;
    for (final medicine in medicines) {
      if (!medicine.isActive) continue;
      for (var i = 0; i < medicine.reminderTimes.length; i++) {
        final time = medicine.reminderTimes[i];
        NotificationService.scheduleDaily(
          id: medicine.id.hashCode + i,
          title: LocaleKeys.notifTitle.tr(),
          body: LocaleKeys.notifBody.tr(namedArgs: {'name': medicine.name}),
          hour: time.hour,
          minute: time.minute,
          payload: {'medicineId': medicine.id},
        );
      }
    }
  }

  Future<void> addMedicine(MedicineEntity medicine) async {
    emit(const MedicineState.loading());
    final result = await addMedicineUseCase(
      AddMedicineParams(userId: userId, medicine: medicine),
    );
    await result.fold(
      (failure) async =>
          emit(MedicineState.error(_mapFailureToKey(failure))),
      (_) async => await loadMedicines(),
    );
  }

  Future<void> updateMedicine(MedicineEntity medicine) async {
    emit(const MedicineState.loading());
    final result = await updateMedicineUseCase(
      UpdateMedicineParams(userId: userId, medicine: medicine),
    );
    result.fold(
      (failure) => emit(MedicineState.error(_mapFailureToKey(failure))),
      (_) => loadMedicines(),
    );
  }

  Future<void> deleteMedicine(String medicineId) async {
    emit(const MedicineState.loading());
    final result = await deleteMedicineUseCase(
      DeleteMedicineParams(userId: userId, medicineId: medicineId),
    );
    result.fold(
      (failure) => emit(MedicineState.error(_mapFailureToKey(failure))),
      (_) => loadMedicines(),
    );
  }

  Future<void> toggleActive(String medicineId, bool isActive) async {
    final result = await toggleMedicineActiveUseCase(
      ToggleMedicineActiveParams(
        userId: userId,
        medicineId: medicineId,
        isActive: isActive,
      ),
    );
    result.fold(
      (failure) => emit(MedicineState.error(_mapFailureToKey(failure))),
      (_) => loadMedicines(),
    );
  }

  Future<bool> recordDose({
    required String medicineId,
    required String medicineName,
    required int scheduledHour,
    required int scheduledMinute,
    required DateTime scheduledDate,
  }) async {
    final result = await recordDoseUseCase(
      RecordDoseParams(
        userId: userId,
        medicineId: medicineId,
        medicineName: medicineName,
        scheduledHour: scheduledHour,
        scheduledMinute: scheduledMinute,
        scheduledDate: scheduledDate,
      ),
    );
    return result.fold((failure) => false, (_) => true);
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
