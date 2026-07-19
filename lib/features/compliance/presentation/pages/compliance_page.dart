import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicine_reminder/core/di/service_locator.dart';
import 'package:medicine_reminder/core/localization/locale_keys.dart';
import 'package:medicine_reminder/core/theme/app_palette.dart';
import 'package:medicine_reminder/core/theme/app_text_styles.dart';
import 'package:medicine_reminder/core/utils/compliance_pdf_generator.dart';
import 'package:medicine_reminder/core/widgets/app_gradient_scaffold.dart';
import 'package:medicine_reminder/core/widgets/custom_button.dart';
import 'package:medicine_reminder/features/compliance/domain/entities/compliance_entity.dart';
import 'package:medicine_reminder/features/compliance/domain/usecases/get_compliance_by_date_usecase.dart';
import 'package:medicine_reminder/features/medicines/domain/entities/medicine_entity.dart';
import 'package:medicine_reminder/features/medicines/presentation/cubit/medicine_cubit.dart';

class CompliancePage extends HookWidget {
  const CompliancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<MedicineCubit>();
    final medicineState = cubit.state;
    final userId = cubit.userId;
    final medicines = medicineState.medicines.where((m) => m.isActive).toList();

    final selectedDate = useState(DateTime.now());
    final complianceRecords = useState<List<ComplianceEntity>>([]);
    final isComplianceLoading = useState(true);

    useEffect(() {
      if (medicineState.isInitial && !medicineState.isLoading && userId.isNotEmpty) {
        cubit.loadMedicines();
      }
      return null;
    }, [userId]);

    useEffect(() {
      if (userId.isEmpty) return null;
      isComplianceLoading.value = true;
      sl<GetComplianceByDateUseCase>()(
        GetComplianceByDateParams(userId: userId, date: selectedDate.value),
      ).then((result) {
        result.fold(
          (_) => complianceRecords.value = [],
          (records) => complianceRecords.value = records,
        );
        isComplianceLoading.value = false;
      });
      return null;
    }, [selectedDate.value]);

    final timelineItems = _buildTimelineItems(context, medicines, complianceRecords.value, selectedDate.value);

    final takenCount = timelineItems.where((t) => t.status == TimelineStatus.taken).length;
    final pastCount = timelineItems.where((t) => t.status == TimelineStatus.taken || t.status == TimelineStatus.pending).length;
    final compliancePercent = pastCount == 0 ? 0.0 : takenCount / pastCount;

    final calendarDays = List.generate(
      7,
      (i) => DateTime.now().subtract(Duration(days: 6 - i)),
    );

    return GradientScaffold(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            _buildHorizontalCalendar(context, calendarDays, selectedDate),
            Expanded(
              child: medicineState.isLoading || (userId.isEmpty && medicineState.isInitial)
                  ? const Center(child: CircularProgressIndicator())
                  : medicineState.isError
                      ? Center(
                          child: Padding(
                            padding: EdgeInsets.all(40.r),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  medicineState.error ?? LocaleKeys.errorGeneric.tr(),
                                  style: context.textStyles.regular16.copyWith(color: AppPalette.grey500),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 16.h),
                                CustomButton(
                                  label: LocaleKeys.retry.tr(),
                                  onPressed: () => cubit.loadMedicines(),
                                  width: 120.w,
                                  height: 44.h,
                                  fontSize: 14.sp,
                                ),
                              ],
                            ),
                          ),
                        )
                      : medicineState.medicines.isEmpty
                      ? Center(
                          child: Padding(
                            padding: EdgeInsets.only(top: 60.h),
                            child: Text(
                              LocaleKeys.noMedicinesTitle.tr(),
                              style: context.textStyles.regular16.copyWith(color: AppPalette.grey500),
                            ),
                          ),
                        )
                      : isComplianceLoading.value
                          ? const Center(child: CircularProgressIndicator())
                          : SingleChildScrollView(
                              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
                              child: timelineItems.isEmpty
                                  ? Center(
                                      child: Padding(
                                        padding: EdgeInsets.only(top: 60.h),
                                        child: Text(
                                          LocaleKeys.noMedicinesTitle.tr(),
                                          style: context.textStyles.regular16.copyWith(color: AppPalette.grey500),
                                        ),
                                      ),
                                    )
                                  : Column(
                                      children: timelineItems.map((item) {
                                return _buildTimelineItem(
                                  context,
                                  time: item.time,
                                  name: item.medicineName,
                                  details: item.details,
                                  status: item.status,
                                  statusText: item.statusText,
                                  icon: item.icon,
                                  medicineId: item.medicineId,
                                  scheduledHour: item.scheduledHour,
                                  scheduledMinute: item.scheduledMinute,
                                  userId: userId,
                                  selectedDate: selectedDate,
                                  complianceRecords: complianceRecords,
                                );
                              }).toList(),
                            ),
                    ),
            ),
            _buildComplianceSummaryCard(
              context,
              compliancePercent,
              takenCount: takenCount,
              missedCount: pastCount - takenCount,
              totalCount: pastCount,
              timelineItems: timelineItems,
              selectedDate: selectedDate.value,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(20.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            LocaleKeys.notificationSchedule.tr(),
            style: context.textStyles.bold28.copyWith(fontSize: 28.sp),
          ),
          SizedBox(height: 8.h),
          Text(
            LocaleKeys.weeklyTrackingSubtitle.tr(),
            style: context.textStyles.regular16.copyWith(
              color: AppPalette.grey600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalCalendar(
    BuildContext context,
    List<DateTime> days,
    ValueNotifier<DateTime> selectedDate,
  ) {
    return SizedBox(
      height: 110.h,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        separatorBuilder: (_, _) => SizedBox(width: 12.w),
        itemBuilder: (context, index) {
          final date = days[index];
          final isToday = _isSameDay(date, DateTime.now());
          final isSelected = _isSameDay(date, selectedDate.value);
          return GestureDetector(
            onTap: () => selectedDate.value = date,
            child: Container(
              width: 72.w,
              decoration: BoxDecoration(
                color: isSelected ? AppPalette.primary500 : AppPalette.white,
                borderRadius: BorderRadius.circular(24.r),
                boxShadow: [
                  if (!isSelected)
                    BoxShadow(
                      color: AppPalette.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _dayName(context, date.weekday),
                    style: context.textStyles.medium14.copyWith(
                      color: isSelected ? AppPalette.white : AppPalette.grey600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    date.day.toString(),
                    style: context.textStyles.bold22.copyWith(
                      color: isSelected ? AppPalette.white : AppPalette.grey900,
                    ),
                  ),
                  if (isToday) ...[
                    SizedBox(height: 4.h),
                    Container(
                      width: 4.r,
                      height: 4.r,
                      decoration: BoxDecoration(
                        color: isSelected ? AppPalette.white : AppPalette.primary500,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimelineItem(
    BuildContext context, {
    required String time,
    required String name,
    required String details,
    required TimelineStatus status,
    String? statusText,
    required IconData icon,
    required String medicineId,
    required int scheduledHour,
    required int scheduledMinute,
    required String userId,
    required ValueNotifier<DateTime> selectedDate,
    required ValueNotifier<List<ComplianceEntity>> complianceRecords,
  }) {
    final isTaken = status == TimelineStatus.taken;
    final isPending = status == TimelineStatus.pending;
    final isUpcoming = status == TimelineStatus.upcoming;

    return Padding(
      padding: EdgeInsets.only(bottom: 24.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Text(
                time,
                style: context.textStyles.medium14.copyWith(
                  color: isUpcoming ? AppPalette.grey400 : AppPalette.grey600,
                ),
              ),
              SizedBox(height: 8.h),
              Container(
                padding: EdgeInsets.all(4.r),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isTaken
                        ? Colors.green
                        : (isPending ? Colors.orange : AppPalette.grey300),
                    width: 2,
                  ),
                ),
                child: Container(
                  width: 14.r,
                  height: 14.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isTaken
                        ? Colors.green
                        : (isPending ? Colors.orange : AppPalette.grey300),
                  ),
                ),
              ),
              if (!isUpcoming)
                Container(width: 1, height: 100.h, color: AppPalette.grey300),
            ],
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Container(
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: isTaken
                    ? const Color(0xFFE8F5E9)
                    : (isUpcoming
                          ? AppPalette.grey900.withValues(alpha: 0.6)
                          : AppPalette.white),
                borderRadius: BorderRadius.circular(24.r),
                boxShadow: isUpcoming
                    ? []
                    : [
                        BoxShadow(
                          color: AppPalette.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          name,
                          style: context.textStyles.bold18.copyWith(
                            color: isUpcoming
                                ? AppPalette.white.withValues(alpha: 0.5)
                                : AppPalette.grey900,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          details,
                          style: context.textStyles.regular14.copyWith(
                            color: isUpcoming
                                ? AppPalette.white.withValues(alpha: 0.3)
                                : AppPalette.grey600,
                          ),
                        ),
                        if (isTaken && statusText != null) ...[
                          SizedBox(height: 12.h),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 6.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2E6B3E),
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  statusText,
                                  style: context.textStyles.medium14.copyWith(
                                    color: AppPalette.white,
                                  ),
                                ),
                                SizedBox(width: 4.w),
                                const Icon(
                                  Icons.check_circle,
                                  color: AppPalette.white,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (isPending) ...[
                          SizedBox(height: 16.h),
                          Wrap(
                            alignment: WrapAlignment.end,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 12.w,
                            runSpacing: 8.h,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 8.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(
                                    color: Colors.red.withValues(alpha: 0.1),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      LocaleKeys.missed.tr(),
                                      style: context.textStyles.medium14
                                          .copyWith(color: Colors.red),
                                    ),
                                    SizedBox(width: 4.w),
                                    const Icon(
                                      Icons.error_outline,
                                      color: Colors.red,
                                      size: 16,
                                    ),
                                  ],
                                ),
                              ),
                              CustomButton(
                                label: LocaleKeys.confirmTake.tr(),
                                onPressed: () async {
                                  final cubit = context.read<MedicineCubit>();
                                  final ok = await cubit.recordDose(
                                    medicineId: medicineId,
                                    medicineName: name,
                                    scheduledHour: scheduledHour,
                                    scheduledMinute: scheduledMinute,
                                    scheduledDate: selectedDate.value,
                                  );
                                  if (ok) {
                                    final now = DateTime.now();
                                    complianceRecords.value = [
                                      ...complianceRecords.value,
                                      ComplianceEntity(
                                        id: '',
                                        medicineId: medicineId,
                                        medicineName: name,
                                        scheduledHour: scheduledHour,
                                        scheduledMinute: scheduledMinute,
                                        takenAt: now,
                                        status: DoseStatus.taken,
                                        date: DateTime(
                                          selectedDate.value.year,
                                          selectedDate.value.month,
                                          selectedDate.value.day,
                                        ),
                                      ),
                                    ];
                                  }
                                },
                                width: 120.w,
                                height: 44.h,
                                fontSize: 14.sp,
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Container(
                    padding: EdgeInsets.all(14.r),
                    decoration: BoxDecoration(
                      color: isUpcoming
                          ? AppPalette.white.withValues(alpha: 0.1)
                          : AppPalette.grey100,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Icon(
                      icon,
                      color: isUpcoming
                          ? AppPalette.white.withValues(alpha: 0.3)
                          : AppPalette.primary500,
                      size: 28.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComplianceSummaryCard(
    BuildContext context,
    double percent, {
    required int takenCount,
    required int missedCount,
    required int totalCount,
    required List<_TimelineItemData> timelineItems,
    required DateTime selectedDate,
  }) {
    final displayPercent = (percent * 100).round();
    return Container(
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: const Color(0xFFC0E6FF),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32.r),
          topRight: Radius.circular(32.r),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  LocaleKeys.complianceOverview.tr(),
                  style: context.textStyles.bold22.copyWith(
                    color: AppPalette.grey900,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  LocaleKeys.complianceMsg.tr(),
                  textAlign: TextAlign.end,
                  style: context.textStyles.regular14.copyWith(
                    color: AppPalette.grey700,
                    height: 1.6,
                  ),
                ),
                SizedBox(height: 16.h),
                CustomButton(
                  label: LocaleKeys.viewReports.tr(),
                  onPressed: () async {
                    final doses = timelineItems.map((item) => CompliancePdfDose(
                      time: item.time,
                      medicineName: item.medicineName,
                      details: item.details,
                      status: item.statusText ?? item.status.name,
                      takenAt: item.statusText,
                    )).toList();

                    final isAr = context.locale.languageCode == 'ar';
                    final labels = CompliancePdfLabels(
                      reportTitle: LocaleKeys.pdfReportTitle.tr(),
                      summaryTitle: LocaleKeys.pdfSummaryTitle.tr(),
                      percentLabel: LocaleKeys.pdfPercentLabel.tr(),
                      takenLabel: LocaleKeys.pdfTakenLabel.tr(),
                      missedLabel: LocaleKeys.pdfMissedLabel.tr(),
                      totalLabel: LocaleKeys.pdfTotalLabel.tr(),
                      dosesTitle: LocaleKeys.pdfDosesTitle.tr(),
                      colTime: LocaleKeys.pdfColTime.tr(),
                      colMedicine: LocaleKeys.pdfColMedicine.tr(),
                      colDetails: LocaleKeys.pdfColDetails.tr(),
                      colStatus: LocaleKeys.pdfColStatus.tr(),
                    );

                    final pdfData = CompliancePdfData(
                      date: selectedDate,
                      takenCount: takenCount,
                      missedCount: missedCount,
                      totalCount: totalCount,
                      compliancePercent: percent,
                      doses: doses,
                      isRtl: isAr,
                      labels: labels,
                    );

                    await CompliancePdfGenerator.generateAndShare(data: pdfData);
                  },
                  width: 140.w,
                  height: 44.h,
                  fontSize: 14.sp,
                  backgroundColor: AppPalette.primary700,
                ),
              ],
            ),
          ),
          SizedBox(width: 24.w),
          SizedBox(
            height: 110.r,
            width: 110.r,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 110.r,
                  width: 110.r,
                  child: CircularProgressIndicator(
                    value: percent,
                    strokeWidth: 10.r,
                    backgroundColor: AppPalette.white.withValues(alpha: 0.3),
                    color: const Color(0xFF2E6B3E),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Text(
                  '$displayPercent%',
                  style: context.textStyles.bold22,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<_TimelineItemData> _buildTimelineItems(
    BuildContext context,
    List<MedicineEntity> medicines,
    List<ComplianceEntity> records,
    DateTime selectedDate,
  ) {
    final items = <_TimelineItemData>[];
    final now = DateTime.now();
    final selectedDay = DateTime(selectedDate.year, selectedDate.month, selectedDate.day);

    for (final medicine in medicines) {
      for (final time in medicine.reminderTimes) {
        final doseTime = DateTime(
          selectedDay.year, selectedDay.month, selectedDay.day,
          time.hour, time.minute,
        );
        final isPast = doseTime.isBefore(now);

        final matchedRecord = records.where((r) =>
          r.medicineId == medicine.id &&
          r.scheduledHour == time.hour &&
          r.scheduledMinute == time.minute,
        ).firstOrNull;

        TimelineStatus status;
        String? statusText;
        if (matchedRecord != null && matchedRecord.status == DoseStatus.taken) {
          status = TimelineStatus.taken;
          if (matchedRecord.takenAt != null) {
            final h = matchedRecord.takenAt!.hour > 12
                ? matchedRecord.takenAt!.hour - 12
                : (matchedRecord.takenAt!.hour == 0 ? 12 : matchedRecord.takenAt!.hour);
            final min = matchedRecord.takenAt!.minute.toString().padLeft(2, '0');
            final period = matchedRecord.takenAt!.hour >= 12
                ? LocaleKeys.pm.tr()
                : LocaleKeys.am.tr();
            statusText = '${LocaleKeys.takenAt.tr()} $h:$min $period';
          }
        } else if (isPast) {
          status = TimelineStatus.pending;
        } else {
          status = TimelineStatus.upcoming;
        }

        final period = time.hour >= 5 && time.hour < 12
            ? LocaleKeys.morning.tr()
            : time.hour >= 12 && time.hour < 17
                ? LocaleKeys.afternoon.tr()
                : LocaleKeys.evening.tr();

        final hour12 = time.hour > 12
            ? time.hour - 12
            : (time.hour == 0 ? 12 : time.hour);
        final minStr = time.minute.toString().padLeft(2, '0');
        final ampm = time.hour >= 12 ? LocaleKeys.pm.tr() : LocaleKeys.am.tr();

        items.add(_TimelineItemData(
          time: '$hour12:$minStr $ampm',
          medicineName: medicine.name,
          details: '${medicine.dosage} ${_localizeUnit(context, medicine.dosageUnit)} • $period',
          status: status,
          statusText: statusText,
          icon: Icons.medication_outlined,
          medicineId: medicine.id,
          scheduledHour: time.hour,
          scheduledMinute: time.minute,
        ));
      }
    }

    items.sort((a, b) {
      final aMin = a.scheduledHour * 60 + a.scheduledMinute;
      final bMin = b.scheduledHour * 60 + b.scheduledMinute;
      return aMin.compareTo(bMin);
    });

    return items;
  }

  String _localizeUnit(BuildContext context, String unit) {
    switch (unit) {
      case 'mg': return LocaleKeys.mg.tr();
      case 'pill': return LocaleKeys.pill.tr();
      case 'capsule': return LocaleKeys.capsule.tr();
      case 'international_units': return LocaleKeys.internationalUnits.tr();
      default: return LocaleKeys.unit.tr();
    }
  }

  String _dayName(BuildContext context, int weekday) {
    switch (weekday) {
      case 1: return LocaleKeys.mon.tr();
      case 2: return LocaleKeys.tue.tr();
      case 3: return LocaleKeys.wed.tr();
      case 4: return LocaleKeys.thu.tr();
      case 5: return LocaleKeys.fri.tr();
      case 6: return LocaleKeys.sat.tr();
      case 7: return LocaleKeys.sun.tr();
      default: return '';
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

class _TimelineItemData {
  final String time;
  final String medicineName;
  final String details;
  final TimelineStatus status;
  final String? statusText;
  final IconData icon;
  final String medicineId;
  final int scheduledHour;
  final int scheduledMinute;

  const _TimelineItemData({
    required this.time,
    required this.medicineName,
    required this.details,
    required this.status,
    this.statusText,
    required this.icon,
    required this.medicineId,
    required this.scheduledHour,
    required this.scheduledMinute,
  });
}

enum TimelineStatus { taken, pending, upcoming }
