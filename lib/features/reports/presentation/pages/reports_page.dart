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
import 'package:medicine_reminder/core/utils/compliance_pdf_generator.dart';
import 'package:medicine_reminder/core/widgets/app_bar.dart';
import 'package:medicine_reminder/core/widgets/app_gradient_scaffold.dart';
import 'package:medicine_reminder/core/widgets/custom_button.dart';
import 'package:medicine_reminder/features/compliance/domain/entities/compliance_entity.dart';
import 'package:medicine_reminder/features/compliance/domain/usecases/get_compliance_by_date_usecase.dart';
import 'package:medicine_reminder/features/medicines/domain/entities/medicine_entity.dart';
import 'package:medicine_reminder/features/medicines/presentation/cubit/medicine_cubit.dart';

class ReportsPage extends HookWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<MedicineCubit>();
    final medicineState = cubit.state;
    final userId = cubit.userId;
    final activeMedicines = medicineState.medicines
        .where((m) => m.isActive)
        .toList();

    final weekCompliance = useState<List<ComplianceEntity>>([]);
    final isLoading = useState(true);

    useEffect(() {
      if (medicineState.isInitial &&
          !medicineState.isLoading &&
          userId.isNotEmpty) {
        cubit.loadMedicines();
      }
      return null;
    }, [userId]);

    useEffect(() {
      if (userId.isEmpty) return null;
      isLoading.value = true;
      final days = List.generate(
        7,
        (i) => DateTime.now().subtract(Duration(days: i)),
      );
      Future.wait(
        days.map(
          (day) => sl<GetComplianceByDateUseCase>()(
            GetComplianceByDateParams(userId: userId, date: day),
          ),
        ),
      ).then((results) {
        final allRecords = <ComplianceEntity>[];
        for (final result in results) {
          result.fold((_) {}, (records) => allRecords.addAll(records));
        }
        weekCompliance.value = allRecords;
        isLoading.value = false;
      });
      return null;
    }, []);

    return GradientScaffold(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppAppBar(
          title: LocaleKeys.reportsTitle.tr(),
          backgroundColor: Colors.transparent,
          showLeading: false,
          actions: [
            IconButton(
              onPressed: () => AppNavigator.pushSettings(context),
              icon: const Icon(Icons.settings_outlined),
            ),
            SizedBox(width: 8.w),
          ],
        ),
        body: isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : SafeArea(
                child: Column(
                  children: [
                    _buildTopActionRow(context, activeMedicines, weekCompliance.value),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Column(
                          children: [
                            _buildWeeklySummaryCard(
                              context,
                              activeMedicines,
                              weekCompliance.value,
                            ),
                            SizedBox(height: 16.h),
                            _buildWeeklyTrendCard(
                              context,
                              activeMedicines,
                              weekCompliance.value,
                            ),
                            SizedBox(height: 16.h),
                            _buildIndividualAnalysisSection(
                              context,
                              activeMedicines,
                              weekCompliance.value,
                            ),
                            SizedBox(height: 24.h),
                            _buildSmartInsightCard(context),
                            SizedBox(height: 24.h),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildTopActionRow(BuildContext context, List<MedicineEntity> activeMedicines, List<ComplianceEntity> weekCompliance) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          CustomButton(
            label: LocaleKeys.exportPdf.tr(),
            onPressed: () async {
              final doses = <CompliancePdfDose>[];
              for (final med in activeMedicines) {
                for (final time in med.reminderTimes) {
                  final matched = weekCompliance.firstWhere(
                    (r) =>
                        r.medicineId == med.id &&
                        r.scheduledHour == time.hour &&
                        r.scheduledMinute == time.minute,
                    orElse: () => ComplianceEntity(
                      id: '',
                      medicineId: med.id,
                      medicineName: med.name,
                      scheduledHour: time.hour,
                      scheduledMinute: time.minute,
                      status: DoseStatus.missed,
                      date: DateTime.now(),
                    ),
                  );
                  final h = time.hour > 12
                      ? time.hour - 12
                      : (time.hour == 0 ? 12 : time.hour);
                  final min = time.minute.toString().padLeft(2, '0');
                  final ampm = time.hour >= 12 ? 'PM' : 'AM';
                  doses.add(CompliancePdfDose(
                    time: '$h:$min $ampm',
                    medicineName: med.name,
                    details:
                        '${med.dosage} ${_localizeUnit(context, med.dosageUnit)}',
                    status: matched.status == DoseStatus.taken
                        ? 'Taken'
                        : 'Missed',
                    takenAt: matched.takenAt != null
                        ? '${matched.takenAt!.hour}:${matched.takenAt!.minute.toString().padLeft(2, '0')}'
                        : null,
                  ));
                }
              }

              final totalScheduled = activeMedicines.fold<int>(
                0,
                (sum, m) => sum + m.reminderTimes.length * 7,
              );
              final totalTaken = weekCompliance
                  .where((r) => r.status == DoseStatus.taken)
                  .length;
              final percent = totalScheduled == 0
                  ? 0.0
                  : totalTaken / totalScheduled;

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
                date: DateTime.now(),
                takenCount: totalTaken,
                missedCount: totalScheduled - totalTaken,
                totalCount: totalScheduled,
                compliancePercent: percent,
                doses: doses,
                isRtl: isAr,
                labels: labels,
              );

              await CompliancePdfGenerator.generateAndShare(data: pdfData);
            },
            width: 160.w,
            height: 48.h,
            fontSize: 14.sp,
            icon: Icons.picture_as_pdf_outlined,
            backgroundColor: const Color(0xFF006688).withValues(alpha: 0.15),
            foregroundColor: const Color(0xFF006688),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklySummaryCard(
    BuildContext context,
    List<MedicineEntity> medicines,
    List<ComplianceEntity> records,
  ) {
    final totalScheduled = medicines.fold<int>(
      0,
      (sum, m) => sum + m.reminderTimes.length * 7,
    );
    final totalTaken = records
        .where((r) => r.status == DoseStatus.taken)
        .length;
    final percent = totalScheduled == 0 ? 0.0 : totalTaken / totalScheduled;

    final last7Days = List.generate(
      7,
      (i) => DateTime.now().subtract(Duration(days: 6 - i)),
    );
    final dailyRates = last7Days.map((day) {
      final dayRecords = records
          .where(
            (r) =>
                r.date.year == day.year &&
                r.date.month == day.month &&
                r.date.day == day.day,
          )
          .toList();
      final taken = dayRecords
          .where((r) => r.status == DoseStatus.taken)
          .length;
      final scheduled = medicines.fold<int>(
        0,
        (sum, m) => sum + m.reminderTimes.length,
      );
      return scheduled == 0 ? 0.0 : taken / scheduled;
    }).toList();

    int longestStreak = 0;
    int current = 0;
    for (final rate in dailyRates) {
      if (rate >= 1.0) {
        current++;
        if (current > longestStreak) longestStreak = current;
      } else {
        current = 0;
      }
    }

    return Container(
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: AppPalette.white,
        borderRadius: BorderRadius.circular(32.r),
        boxShadow: [
          BoxShadow(
            color: AppPalette.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            height: 140.r,
            width: 140.r,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 120.r,
                  width: 120.r,
                  child: CircularProgressIndicator(
                    value: percent,
                    strokeWidth: 10.r,
                    backgroundColor: AppPalette.grey100,
                    color: const Color(0xFF2E6B3E),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Text(
                  '${(percent * 100).round()}%',
                  style: context.textStyles.bold24.copyWith(
                    color: const Color(0xFF004D66),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 24.h),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                percent >= 0.8
                    ? LocaleKeys.excellentPerformance.tr()
                    : LocaleKeys.currentAdherence.tr(),
                style: context.textStyles.medium12.copyWith(
                  color: Colors.green,
                ),
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            LocaleKeys.monthlySummary.tr(),
            style: context.textStyles.bold18.copyWith(
              color: AppPalette.grey900,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            LocaleKeys.monthSummaryMsg.tr(),
            textAlign: TextAlign.center,
            style: context.textStyles.regular14.copyWith(
              color: AppPalette.grey600,
              height: 1.5,
            ),
          ),
          SizedBox(height: 24.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildSimpleStat(
                context,
                '$totalTaken/$totalScheduled',
                LocaleKeys.completedDoses.tr(),
              ),
              Container(width: 1, height: 30.h, color: AppPalette.grey200),
              _buildSimpleStat(
                context,
                '$longestStreak ${LocaleKeys.days.tr()}',
                LocaleKeys.longestStreak.tr(),
                valueColor: Colors.green,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleStat(
    BuildContext context,
    String value,
    String label, {
    Color? valueColor,
  }) {
    return Column(
      children: [
        Text(
          value,
          style: context.textStyles.bold16.copyWith(
            color: valueColor ?? const Color(0xFF006688),
          ),
        ),
        Text(
          label,
          style: context.textStyles.regular12.copyWith(
            color: AppPalette.grey500,
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyTrendCard(
    BuildContext context,
    List<MedicineEntity> medicines,
    List<ComplianceEntity> records,
  ) {
    final last7Days = List.generate(
      7,
      (i) => DateTime.now().subtract(Duration(days: 6 - i)),
    );
    final dailyRates = last7Days.map((day) {
      final dayRecords = records
          .where(
            (r) =>
                r.date.year == day.year &&
                r.date.month == day.month &&
                r.date.day == day.day,
          )
          .toList();
      final taken = dayRecords
          .where((r) => r.status == DoseStatus.taken)
          .length;
      final scheduled = medicines.fold<int>(
        0,
        (sum, m) => sum + m.reminderTimes.length,
      );
      return scheduled == 0 ? 0.0 : taken / scheduled;
    }).toList();

    final firstHalf = dailyRates.take(3).toList();
    final secondHalf = dailyRates.skip(3).take(3).toList();
    final firstAvg = firstHalf.isEmpty
        ? 0.0
        : firstHalf.reduce((a, b) => a + b) / firstHalf.length;
    final secondAvg = secondHalf.isEmpty
        ? 0.0
        : secondHalf.reduce((a, b) => a + b) / secondHalf.length;
    final trend = secondAvg - firstAvg;

    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7F9),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            LocaleKeys.weeklyTrend.tr(),
            style: context.textStyles.bold16.copyWith(
              color: AppPalette.grey600,
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: dailyRates.map((rate) {
              final barH = (rate * 100).clamp(10.0, 100.0);
              return _buildBar(barH.h, const Color(0xFF2E6B3E));
            }).toList(),
          ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                trend >= 0 ? Icons.trending_up : Icons.trending_down,
                color: trend >= 0 ? Colors.green : Colors.red,
                size: 16,
              ),
              SizedBox(width: 4.w),
              Text(
                '${trend >= 0 ? "+" : ""}${(trend * 100).round()}% ${LocaleKeys.trendComparison.tr()}',
                style: context.textStyles.medium14.copyWith(
                  color: trend >= 0 ? Colors.green : Colors.red,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBar(double height, Color color) {
    return Container(
      width: 30.w,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6.r),
      ),
    );
  }

  Widget _buildIndividualAnalysisSection(
    BuildContext context,
    List<MedicineEntity> medicines,
    List<ComplianceEntity> records,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox.shrink(),
            Text(
              LocaleKeys.individualMedAnalysis.tr(),
              style: context.textStyles.bold16.copyWith(
                color: AppPalette.grey900,
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        if (medicines.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 20.h),
            child: Center(
              child: Text(
                LocaleKeys.noMedicinesTitle.tr(),
                style: context.textStyles.regular14.copyWith(
                  color: AppPalette.grey500,
                ),
              ),
            ),
          )
        else
          ...medicines.map((m) {
            final medRecords = records
                .where((r) => r.medicineId == m.id)
                .toList();
            final takenCount = medRecords
                .where((r) => r.status == DoseStatus.taken)
                .length;
            final scheduledCount = m.reminderTimes.length * 7;
            final adh = scheduledCount == 0 ? 0.0 : takenCount / scheduledCount;
            final delays = medRecords.where((r) => r.takenAt != null).map((r) {
              final scheduledMin = r.scheduledHour * 60 + r.scheduledMinute;
              final takenMin = r.takenAt!.hour * 60 + r.takenAt!.minute;
              return takenMin - scheduledMin;
            }).toList();
            final avgDelay = delays.isEmpty
                ? 0
                : delays.reduce((a, b) => a + b) ~/ delays.length;
            final isWarning = adh < 0.8;
            return Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: _buildMedAnalysisCard(
                context,
                name: m.name,
                details:
                    '${m.dosage} ${_localizeUnit(context, m.dosageUnit)} • ${_localizeFrequency(context, m.frequency)}',
                adherence: '${(adh * 100).round()}%',
                delay: '$avgDelay ${LocaleKeys.minutes.tr()}',
                icon: Icons.medication_outlined,
                isWarning: isWarning,
              ),
            );
          }),
      ],
    );
  }

  String _localizeUnit(BuildContext context, String unit) {
    switch (unit) {
      case 'mg':
        return LocaleKeys.mg.tr();
      case 'pill':
        return LocaleKeys.pill.tr();
      case 'capsule':
        return LocaleKeys.capsule.tr();
      case 'international_units':
        return LocaleKeys.internationalUnits.tr();
      default:
        return LocaleKeys.unit.tr();
    }
  }

  String _localizeFrequency(BuildContext context, Frequency frequency) {
    switch (frequency) {
      case Frequency.daily:
        return LocaleKeys.frequencyDaily.tr();
      case Frequency.weekly:
        return LocaleKeys.frequencyWeekly.tr();
      case Frequency.asNeeded:
        return LocaleKeys.frequencyAsNeeded.tr();
    }
  }

  Widget _buildMedAnalysisCard(
    BuildContext context, {
    required String name,
    required String details,
    required String adherence,
    required String delay,
    required IconData icon,
    bool isWarning = false,
  }) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppPalette.white,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Row(
        children: [
          Column(
            children: [
              Text(
                adherence,
                style: context.textStyles.bold16.copyWith(
                  color: isWarning ? Colors.orange[800] : Colors.green,
                ),
              ),
              Text(
                LocaleKeys.currentAdherence.tr(),
                style: context.textStyles.regular10.copyWith(
                  color: AppPalette.grey500,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                delay,
                style: context.textStyles.bold16.copyWith(
                  color: isWarning ? Colors.red : AppPalette.grey900,
                ),
              ),
              Text(
                LocaleKeys.avgDelay.tr(),
                style: context.textStyles.regular10.copyWith(
                  color: AppPalette.grey500,
                ),
              ),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(name, style: context.textStyles.bold16),
              Text(
                details,
                style: context.textStyles.regular14.copyWith(
                  color: AppPalette.grey600,
                ),
              ),
              SizedBox(height: 8.h),
              Container(
                width: 100.w,
                height: 20.h,
                decoration: BoxDecoration(
                  color: AppPalette.grey100,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor:
                      double.tryParse(adherence.replaceAll('%', '')) != null
                      ? (double.parse(adherence.replaceAll('%', '')) / 100)
                            .clamp(0.0, 1.0)
                      : 0.0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: isWarning ? Colors.orange : Colors.green,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(width: 16.w),
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: isWarning ? Colors.orange[50] : AppPalette.grey100,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Icon(
              icon,
              color: isWarning ? Colors.orange[800] : AppPalette.primary500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmartInsightCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: const Color(0xFF102A33),
        borderRadius: BorderRadius.circular(32.r),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: const BoxDecoration(
              color: Color(0xFF006688),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.lightbulb_outline, color: AppPalette.white),
          ),
          SizedBox(height: 16.h),
          Text(
            LocaleKeys.smartInsightTitle.tr(),
            style: context.textStyles.bold18.copyWith(color: AppPalette.white),
          ),
          SizedBox(height: 12.h),
          Text(
            LocaleKeys.smartInsightMsg.tr(),
            textAlign: TextAlign.center,
            style: context.textStyles.regular14.copyWith(
              color: AppPalette.white.withValues(alpha: 0.7),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
