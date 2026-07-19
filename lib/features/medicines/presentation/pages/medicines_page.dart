import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicine_reminder/core/di/service_locator.dart';
import 'package:medicine_reminder/core/localization/locale_keys.dart';
import 'package:medicine_reminder/core/router/app_navigator.dart';
import 'package:medicine_reminder/core/theme/app_palette.dart';
import 'package:medicine_reminder/core/theme/app_text_styles.dart';
import 'package:medicine_reminder/core/widgets/app_bar.dart';
import 'package:medicine_reminder/core/widgets/app_empty_state.dart';
import 'package:medicine_reminder/core/widgets/app_error_widget.dart';
import 'package:medicine_reminder/core/widgets/app_gradient_scaffold.dart';
import 'package:medicine_reminder/core/widgets/app_shimmer.dart';
import 'package:medicine_reminder/core/widgets/app_toast.dart';
import 'package:medicine_reminder/core/widgets/custom_button.dart';
import 'package:medicine_reminder/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:medicine_reminder/features/compliance/domain/entities/compliance_entity.dart';
import 'package:medicine_reminder/features/compliance/domain/usecases/get_compliance_by_date_usecase.dart';
import 'package:medicine_reminder/features/medicines/domain/entities/medicine_entity.dart';
import 'package:medicine_reminder/features/medicines/presentation/cubit/medicine_cubit.dart';
import 'package:medicine_reminder/features/medicines/presentation/cubit/medicine_state.dart';

class MedicinesPage extends HookWidget {
  const MedicinesPage({super.key});

  String _timeBasedGreeting(BuildContext context, String firstName) {
    final hour = DateTime.now().hour;
    String key;
    if (hour < 12) {
      key = LocaleKeys.greetingMorning;
    } else if (hour < 17) {
      key = LocaleKeys.greetingAfternoon;
    } else {
      key = LocaleKeys.greetingEvening;
    }
    return key.tr(args: [firstName]);
  }

  @override
  Widget build(BuildContext context) {
    useEffect(() {
      context.read<MedicineCubit>().loadMedicines();
      return null;
    }, []);

    final cubit = context.watch<MedicineCubit>();
    final userId = cubit.userId;
    final complianceRecords = useState<List<ComplianceEntity>>([]);
    final complianceLoaded = useState(false);

    useEffect(() {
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

    final user = context.watch<AuthCubit>().state.user;
    final firstName = user?.name.split(' ').firstOrNull ?? '';
    final greeting = _timeBasedGreeting(context, firstName);

    return GradientScaffold(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppAppBar(
          title: LocaleKeys.appName.tr(),
          backgroundColor: Colors.transparent,
          showLeading: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_none_rounded),
              onPressed: () => AppNavigator.pushNotifications(context),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => AppNavigator.pushAddMedicine(context),
          backgroundColor: AppPalette.primary500,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: const Icon(
            Icons.add_rounded,
            color: AppPalette.white,
            size: 30,
          ),
        ),
        body: BlocSelector<MedicineCubit, MedicineState, MedicineState>(
          selector: (state) => state,
          builder: (context, state) {
            if ((state.isLoading || state.isInitial) &&
                state.medicines.isEmpty) {
              return _buildLoadingShimmer();
            }
            if (state.isError && state.medicines.isEmpty) {
              return _buildErrorState(context, state.error ?? '');
            }
            if (state.medicines.isEmpty) {
              return _buildEmptyState(context);
            }
            return _buildMedicineList(
              context,
              state.medicines,
              greeting,
              todayCompliance: complianceRecords.value,
              complianceRecords: complianceRecords,
              complianceLoaded: complianceLoaded.value,
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoadingShimmer() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
        child: Column(
          children: [
            AppShimmer(
              isLoading: true,
              child: Container(
                height: 280.h,
                decoration: BoxDecoration(
                  color: AppPalette.white,
                  borderRadius: BorderRadius.circular(32.r),
                ),
              ),
            ),
            SizedBox(height: 24.h),
            ...List.generate(
              3,
              (i) => Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: AppShimmer(
                  isLoading: true,
                  child: Container(
                    height: 80.h,
                    decoration: BoxDecoration(
                      color: AppPalette.white,
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    return Center(
      child: AppErrorWidget(
        message: error.tr(),
        onRetry: () => context.read<MedicineCubit>().loadMedicines(),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return SafeArea(
      child: AppEmptyState(
        icon: Icons.medication_outlined,
        title: LocaleKeys.noMedicinesTitle.tr(),
        subtitle: LocaleKeys.noMedicinesSubtitle.tr(),
      ),
    );
  }

  Widget _buildMedicineList(
    BuildContext context,
    List<MedicineEntity> medicines,
    String greeting, {
    required List<ComplianceEntity> todayCompliance,
    required ValueNotifier<List<ComplianceEntity>> complianceRecords,
    required bool complianceLoaded,
  }) {
    const homeMax = 3;
    final displayMedicines = medicines.take(homeMax).toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderCard(context, medicines, greeting, todayCompliance: todayCompliance),
            SizedBox(height: 24.h),
            _buildWeeklyReportCard(context),
            SizedBox(height: 24.h),
            _buildSectionHeader(
              context,
              LocaleKeys.myMedicines.tr(),
              medicines.length,
              showSeeAll: medicines.length > homeMax,
            ),
            SizedBox(height: 16.h),
            ...displayMedicines.map(
              (medicine) => Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: _buildMedicineCard(
                  context, medicine,
                  todayCompliance: todayCompliance,
                  complianceRecords: complianceRecords,
                  complianceLoaded: complianceLoaded,
                ),
              ),
            ),
            SizedBox(height: 24.h),
            _buildHealthTipsCard(context),
            SizedBox(height: 80.h),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(
    BuildContext context,
    List<MedicineEntity> medicines,
    String greeting, {
    required List<ComplianceEntity> todayCompliance,
  }) {
    final activeMedicines = medicines.where((m) => m.isActive).toList();
    final totalDosesToday = activeMedicines.fold<int>(
      0,
      (sum, m) => sum + m.reminderTimes.length,
    );
    final completedCount = todayCompliance
        .where((r) => r.status == DoseStatus.taken)
        .length;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: AppPalette.white,
        borderRadius: BorderRadius.circular(32.r),
        boxShadow: [
          BoxShadow(
            color: AppPalette.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            greeting,
            style: context.textStyles.bold20.copyWith(fontSize: 28.sp),
          ),
          SizedBox(height: 4.h),
          Text(
            '${medicines.length} ${LocaleKeys.myMedicines.tr()}',
            style: context.textStyles.regular14.copyWith(
              color: AppPalette.grey600,
            ),
          ),
          SizedBox(height: 24.h),
          Row(
            children: [
              _buildStatCard(
                context,
                '$completedCount / $totalDosesToday',
                LocaleKeys.completedDoses.tr(),
                Icons.check_circle_outline,
                const Color(0xFF2E6B3E),
              ),
              SizedBox(width: 12.w),
              _buildStatCard(
                context,
                '${activeMedicines.length}',
                LocaleKeys.continuousDays.tr(),
                Icons.local_fire_department_outlined,
                AppPalette.primary500,
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Text(
              LocaleKeys.progressMsg.tr(
                args: ['$totalDosesToday'],
              ),
              textAlign: TextAlign.center,
              style: context.textStyles.regular16.copyWith(
                color: AppPalette.grey600,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String value,
    String label,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24.sp),
            SizedBox(height: 8.h),
            Text(
              value,
              style: context.textStyles.bold24.copyWith(color: color),
            ),
            Text(
              label,
              style: context.textStyles.regular16.copyWith(
                color: AppPalette.grey600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyReportCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: const Color(0xFF102A33),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: AppPalette.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: const Icon(
              Icons.trending_up_rounded,
              color: Colors.green,
              size: 28,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  LocaleKeys.weeklyReport.tr(),
                  style: context.textStyles.bold18.copyWith(
                    color: AppPalette.white,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  LocaleKeys.weeklyReportMsg.tr(),
                  textAlign: TextAlign.end,
                  style: context.textStyles.regular16.copyWith(
                    color: AppPalette.white.withValues(alpha: 0.7),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    int count, {
    bool showSeeAll = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (showSeeAll)
          GestureDetector(
            onTap: () => AppNavigator.pushAllMedicines(context),
            child: Row(
              children: [
                Text(
                  LocaleKeys.seeAll.tr(),
                  style: context.textStyles.medium14.copyWith(
                    color: AppPalette.primary500,
                  ),
                ),
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 16.sp,
                  color: AppPalette.primary500,
                ),
              ],
            ),
          )
        else
          const SizedBox.shrink(),
        Text(
          '$title ($count)',
          style: context.textStyles.bold18.copyWith(color: AppPalette.grey800),
        ),
      ],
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
      case 'mg':
        return LocaleKeys.mg.tr();
      case 'pill':
        return LocaleKeys.pill.tr();
      case 'capsule':
        return LocaleKeys.capsule.tr();
      case 'unit':
        return LocaleKeys.unit.tr();
      case 'international_units':
        return LocaleKeys.internationalUnits.tr();
      default:
        return unit;
    }
  }

  Widget _buildHealthTipsCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7F9),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: AppPalette.primary50,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: const Icon(
              Icons.auto_awesome_outlined,
              color: AppPalette.primary500,
              size: 28,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  LocaleKeys.healthTips.tr(),
                  style: context.textStyles.bold18.copyWith(
                    color: AppPalette.grey900,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  LocaleKeys.healthTipsDesc.tr(),
                  textAlign: TextAlign.end,
                  style: context.textStyles.regular18.copyWith(
                    color: AppPalette.grey600,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 8.h),
                GestureDetector(
                  onTap: () => AppNavigator.pushHealthTips(context),
                  child: Text(
                    LocaleKeys.readMore.tr(),
                    style: context.textStyles.bold14.copyWith(
                      color: AppPalette.primary500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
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
