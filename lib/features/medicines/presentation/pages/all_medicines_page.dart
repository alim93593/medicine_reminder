import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicine_reminder/core/di/service_locator.dart';
import 'package:medicine_reminder/core/localization/locale_keys.dart';
import 'package:medicine_reminder/core/theme/app_palette.dart';
import 'package:medicine_reminder/core/theme/app_text_styles.dart';
import 'package:medicine_reminder/core/widgets/app_bar.dart';
import 'package:medicine_reminder/core/widgets/app_gradient_scaffold.dart';
import 'package:medicine_reminder/core/widgets/app_toast.dart';
import 'package:medicine_reminder/core/widgets/custom_button.dart';
import 'package:medicine_reminder/features/compliance/domain/entities/compliance_entity.dart';
import 'package:medicine_reminder/features/compliance/domain/usecases/get_compliance_by_date_usecase.dart';
import 'package:medicine_reminder/features/medicines/domain/entities/medicine_entity.dart';
import 'package:medicine_reminder/features/medicines/presentation/cubit/medicine_cubit.dart';
import 'package:medicine_reminder/features/medicines/presentation/cubit/medicine_state.dart';

class AllMedicinesPage extends HookWidget {
  const AllMedicinesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final complianceRecords = useState<List<ComplianceEntity>>([]);
    final complianceLoaded = useState(false);
    final itemsToShow = useState(10);
    const pageSize = 10;

    useEffect(() {
      final userId = context.read<MedicineCubit>().userId;
      if (userId.isEmpty) return null;
      sl<GetComplianceByDateUseCase>()(
        GetComplianceByDateParams(userId: userId, date: DateTime.now()),
      ).then((result) {
        result.fold(
          (_) => complianceRecords.value = [],
          (records) => complianceRecords.value = records,
        );
        complianceLoaded.value = true;
      });
      return null;
    }, []);

    return GradientScaffold(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppAppBar(
          title: LocaleKeys.myMedicines.tr(),
          backgroundColor: Colors.transparent,
          showLeading: true,
        ),
        body: BlocSelector<MedicineCubit, MedicineState, MedicineState>(
          selector: (state) => state,
          builder: (context, state) {
            final medicines = state.medicines;
            final displayMedicines = medicines.take(itemsToShow.value).toList();
            final hasMore = itemsToShow.value < medicines.length;

            return SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                child: Column(
                  children: [
                    Text(
                      '${LocaleKeys.myMedicines.tr()} (${medicines.length})',
                      style: context.textStyles.bold18.copyWith(color: AppPalette.grey800),
                    ),
                    SizedBox(height: 16.h),
                    ...displayMedicines.map(
                      (medicine) => Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                      child: _buildMedicineCard(
                        context, medicine,
                        todayCompliance: complianceRecords.value,
                        complianceRecords: complianceRecords,
                        complianceLoaded: complianceLoaded.value,
                      ),
                      ),
                    ),
                    if (hasMore) ...[
                      SizedBox(height: 8.h),
                      Center(
                        child: TextButton.icon(
                          onPressed: () => itemsToShow.value += pageSize,
                          icon: const Icon(Icons.expand_more_rounded),
                          label: Text(LocaleKeys.loadMore.tr()),
                          style: TextButton.styleFrom(
                            foregroundColor: AppPalette.primary500,
                            textStyle: context.textStyles.bold16,
                          ),
                        ),
                      ),
                    ],
                    SizedBox(height: 80.h),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMedicineCard(
    BuildContext context,
    MedicineEntity medicine, {
    required List<ComplianceEntity> todayCompliance,
    required ValueNotifier<List<ComplianceEntity>> complianceRecords,
    required bool complianceLoaded,
  }) {
    bool isTimeTaken(ReminderTime t) => todayCompliance.any((r) =>
      r.medicineId == medicine.id &&
      r.scheduledHour == t.hour &&
      r.scheduledMinute == t.minute &&
      r.status == DoseStatus.taken,
    );

    final allTaken = medicine.reminderTimes.every(isTimeTaken);
    final nearest = _findNearestPendingTime(medicine, todayCompliance);

    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppPalette.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: AppPalette.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      medicine.name,
                      style: context.textStyles.bold20.copyWith(
                        color: AppPalette.grey900,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      '${medicine.dosage} ${_dosageUnitLabel(medicine.dosageUnit)}',
                      style: context.textStyles.regular16.copyWith(
                        color: AppPalette.grey600,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  _frequencyBadge(context, medicine.frequency),
                  SizedBox(width: 8.w),
                  GestureDetector(
                    onTap: () => context.read<MedicineCubit>().toggleActive(
                      medicine.id,
                      !medicine.isActive,
                    ),
                    child: Container(
                      padding: EdgeInsets.all(10.r),
                      decoration: BoxDecoration(
                        color: medicine.isActive
                            ? AppPalette.primary50
                            : AppPalette.grey100,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        medicine.isActive
                            ? Icons.notifications_active_rounded
                            : Icons.notifications_off_rounded,
                        color: medicine.isActive
                            ? AppPalette.primary500
                            : AppPalette.grey400,
                        size: 24.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            alignment: WrapAlignment.end,
            children: medicine.reminderTimes.map((t) {
              final taken = isTimeTaken(t);
              final period = t.hour >= 12
                  ? LocaleKeys.pm.tr()
                  : LocaleKeys.am.tr();
              final h = t.hour > 12 ? t.hour - 12 : (t.hour == 0 ? 12 : t.hour);
              final timeStr =
                  '${h.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')} $period';
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: taken ? const Color(0xFFE8F5E9) : AppPalette.grey100,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (taken) ...[
                      const Icon(Icons.check_circle, color: Colors.green, size: 16),
                      SizedBox(width: 4.w),
                    ],
                    Text(
                      timeStr,
                      style: context.textStyles.medium14.copyWith(
                        color: taken ? const Color(0xFF2E6B3E) : AppPalette.primary500,
                        decoration: taken ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          if (medicine.isActive && complianceLoaded) ...[
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (allTaken)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.check_circle, color: Color(0xFF2E6B3E), size: 20),
                        SizedBox(width: 8.w),
                        Text(
                          LocaleKeys.allDosesTaken.tr(),
                          style: context.textStyles.bold16.copyWith(
                            color: const Color(0xFF2E6B3E),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  CustomButton(
                    label: nearest != null
                        ? '${LocaleKeys.takeNow.tr()} ${_formatTime(nearest)}'
                        : LocaleKeys.takeNow.tr(),
                    onPressed: nearest != null
                        ? () => _showTakeConfirmation(context, medicine, nearest, complianceRecords)
                        : null,
                    width: nearest != null ? 200.w : 140.w,
                    height: 42.h,
                    fontSize: 14.sp,
                    icon: Icons.check_circle_outline,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _formatTime(ReminderTime t) {
    final period = t.hour >= 12 ? LocaleKeys.pm.tr() : LocaleKeys.am.tr();
    final h = t.hour > 12 ? t.hour - 12 : (t.hour == 0 ? 12 : t.hour);
    return '${h.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')} $period';
  }

  ReminderTime? _findNearestPendingTime(
    MedicineEntity medicine,
    List<ComplianceEntity> records,
  ) {
    final now = DateTime.now();
    final nowMinutes = now.hour * 60 + now.minute;
    final notTaken = <ReminderTime>[];
    for (final t in medicine.reminderTimes) {
      final isTaken = records.any((r) =>
        r.medicineId == medicine.id &&
        r.scheduledHour == t.hour &&
        r.scheduledMinute == t.minute &&
        r.status == DoseStatus.taken,
      );
      if (!isTaken) notTaken.add(t);
    }
    if (notTaken.isEmpty) return null;
    notTaken.sort((a, b) {
      final aMin = a.hour * 60 + a.minute;
      final bMin = b.hour * 60 + b.minute;
      return (aMin - nowMinutes).abs().compareTo((bMin - nowMinutes).abs());
    });
    return notTaken.first;
  }

  String _dosageUnitLabel(String unit) {
    switch (unit) {
      case 'mg': return LocaleKeys.mg.tr();
      case 'pill': return LocaleKeys.pill.tr();
      case 'capsule': return LocaleKeys.capsule.tr();
      case 'unit': return LocaleKeys.unit.tr();
      case 'international_units': return LocaleKeys.internationalUnits.tr();
      default: return unit;
    }
  }

  Future<void> _showTakeConfirmation(
    BuildContext context,
    MedicineEntity medicine,
    ReminderTime scheduledTime,
    ValueNotifier<List<ComplianceEntity>> complianceRecords,
  ) async {
    final now = TimeOfDay.now();
    final period = scheduledTime.hour >= 12 ? LocaleKeys.pm.tr() : LocaleKeys.am.tr();
    final h = scheduledTime.hour > 12
        ? scheduledTime.hour - 12
        : (scheduledTime.hour == 0 ? 12 : scheduledTime.hour);
    final timeStr =
        '${h.toString().padLeft(2, '0')}:${scheduledTime.minute.toString().padLeft(2, '0')} $period';
    final taken = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(medicine.name),
        content: Text(
          '${LocaleKeys.takeNow.tr()} ${medicine.dosage} ${_dosageUnitLabel(medicine.dosageUnit)} ($timeStr)?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(LocaleKeys.cancel.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(LocaleKeys.confirm.tr()),
          ),
        ],
      ),
    );
    if (taken == true) {
      if (!context.mounted) return;
      final ok = await context.read<MedicineCubit>().recordDose(
        medicineId: medicine.id,
        medicineName: medicine.name,
        scheduledHour: scheduledTime.hour,
        scheduledMinute: scheduledTime.minute,
        scheduledDate: DateTime.now(),
      );
      if (!context.mounted) return;
      if (ok) {
        complianceRecords.value = [
          ...complianceRecords.value,
          ComplianceEntity(
            id: '',
            medicineId: medicine.id,
            medicineName: medicine.name,
            scheduledHour: scheduledTime.hour,
            scheduledMinute: scheduledTime.minute,
            takenAt: DateTime.now(),
            status: DoseStatus.taken,
            date: DateTime.now(),
          ),
        ];
        AppToast.success(
          context,
          '${LocaleKeys.takenAt.tr()} ${now.format(context)}',
        );
      } else {
        AppToast.error(context, LocaleKeys.errorGeneric.tr());
      }
    }
  }

  Widget _frequencyBadge(BuildContext context, Frequency frequency) {
    String label;
    switch (frequency) {
      case Frequency.daily:
        label = LocaleKeys.frequencyDaily.tr();
      case Frequency.weekly:
        label = LocaleKeys.frequencyWeekly.tr();
      case Frequency.asNeeded:
        label = LocaleKeys.frequencyAsNeeded.tr();
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: const Color(0xFF2E6B3E).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        label,
        style: context.textStyles.medium16.copyWith(
          color: const Color(0xFF2E6B3E),
        ),
      ),
    );
  }
}
