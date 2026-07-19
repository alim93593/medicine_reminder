import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicine_reminder/core/localization/locale_keys.dart';
import 'package:medicine_reminder/core/theme/app_palette.dart';
import 'package:medicine_reminder/core/theme/app_text_styles.dart';
import 'package:medicine_reminder/core/widgets/app_bar.dart';
import 'package:medicine_reminder/core/widgets/app_gradient_scaffold.dart';
import 'package:medicine_reminder/core/widgets/app_toast.dart';
import 'package:medicine_reminder/core/widgets/custom_button.dart';
import 'package:medicine_reminder/core/widgets/custom_text_field.dart';
import 'package:medicine_reminder/features/medicines/domain/entities/medicine_entity.dart';
import 'package:medicine_reminder/features/medicines/presentation/cubit/medicine_cubit.dart';
import 'package:medicine_reminder/features/medicines/presentation/cubit/medicine_state.dart';

const List<String> _dosageUnits = [
  'mg',
  'pill',
  'capsule',
  'unit',
  'international_units',
];

class AddMedicinePage extends HookWidget {
  const AddMedicinePage({super.key});

  @override
  Widget build(BuildContext context) {
    final nameController = useTextEditingController();
    final doseController = useTextEditingController();
    final notesController = useTextEditingController();
    final selectedFrequency = useState(Frequency.daily);
    final selectedDosageUnit = useState(_dosageUnits.first);
    final reminderTimes = useState<List<ReminderTime>>([]);

    Future<void> pickTimeAndAdd() async {
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      if (picked != null) {
        reminderTimes.value = [
          ...reminderTimes.value,
          ReminderTime(hour: picked.hour, minute: picked.minute),
        ];
      }
    }

    Future<void> removeTime(int index) async {
      reminderTimes.value = [
        for (int i = 0; i < reminderTimes.value.length; i++)
          if (i != index) reminderTimes.value[i],
      ];
    }

    String formatTime(ReminderTime t) {
      final period = t.hour >= 12 ? LocaleKeys.pm.tr() : LocaleKeys.am.tr();
      final h = t.hour > 12 ? t.hour - 12 : (t.hour == 0 ? 12 : t.hour);
      return '${h.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')} $period';
    }

    return BlocListener<MedicineCubit, MedicineState>(
      listener: (context, state) {
        if (state.isSuccess) {
          AppToast.success(context, LocaleKeys.medicineAddedSuccess.tr());
          Navigator.pop(context);
        } else if (state.isError) {
          AppToast.error(context, state.error?.tr() ?? '');
        }
      },
      child: GradientScaffold(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppAppBar(
            titleWidget: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  LocaleKeys.addDoseTitle.tr(),
                  style: context.textStyles.bold20.copyWith(
                    fontSize: 22.sp,
                    color: AppPalette.grey900,
                  ),
                ),
                Text(
                  LocaleKeys.addDoseSubtitle.tr(),
                  style: context.textStyles.regular16.copyWith(
                    color: AppPalette.grey600,
                  ),
                ),
              ],
            ),
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Container(
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: AppPalette.white,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: const Icon(
                  Icons.close_rounded,
                  color: AppPalette.grey900,
                ),
              ),
            ),
            backgroundColor: Colors.transparent,
            centerTitle: false,
          ),
          body: BlocSelector<MedicineCubit, MedicineState, bool>(
            selector: (state) => state.isLoading,
            builder: (context, isLoading) {
              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        children: [
                          SizedBox(height: 10.h),
                          _buildMedicineNameField(context, nameController),
                          SizedBox(height: 16.h),
                          _buildDoseAmountField(
                            context,
                            doseController,
                            selectedDosageUnit,
                          ),
                          SizedBox(height: 16.h),
                          _buildFrequencySelector(
                            context,
                            selectedFrequency,
                          ),
                          SizedBox(height: 16.h),
                          _buildReminderTimesSection(
                            context,
                            reminderTimes,
                            pickTimeAndAdd,
                            removeTime,
                            formatTime,
                          ),
                          SizedBox(height: 16.h),
                          _buildNotesField(context, notesController),
                          SizedBox(height: 24.h),
                          _buildWellnessRitualsCard(context),
                          SizedBox(height: 24.h),
                        ],
                      ),
                    ),
                  ),
                  _buildSaveButton(
                    context,
                    isLoading,
                    nameController,
                    doseController,
                    notesController,
                    selectedFrequency,
                    selectedDosageUnit,
                    reminderTimes,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFormCard({
    required BuildContext context,
    required String label,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppPalette.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: AppPalette.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            label,
            style: context.textStyles.bold18.copyWith(
              color: AppPalette.primary700,
            ),
          ),
          SizedBox(height: 12.h),
          child,
        ],
      ),
    );
  }

  Widget _buildMedicineNameField(
    BuildContext context,
    TextEditingController controller,
  ) {
    return _buildFormCard(
      context: context,
      label: LocaleKeys.medicineNameLabel.tr(),
      child: CustomTextField(
        controller: controller,
        hint: LocaleKeys.medicineNameHint.tr(),
        prefixIcon: const Icon(Icons.medication_outlined),
        filled: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      ),
    );
  }

  Widget _buildDoseAmountField(
    BuildContext context,
    TextEditingController controller,
    ValueNotifier<String> selectedDosageUnit,
  ) {
    return _buildFormCard(
      context: context,
      label: LocaleKeys.doseAmountLabel.tr(),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              final currentIndex = _dosageUnits.indexOf(
                selectedDosageUnit.value,
              );
              final nextIndex = (currentIndex + 1) % _dosageUnits.length;
              selectedDosageUnit.value = _dosageUnits[nextIndex];
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: AppPalette.grey100,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _dosageUnitLabel(selectedDosageUnit.value),
                    style: context.textStyles.medium20,
                  ),
                  SizedBox(width: 4.w),
                  Icon(
                    Icons.swap_vert_rounded,
                    size: 20.sp,
                    color: AppPalette.grey600,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: CustomTextField(
              controller: controller,
              hint: LocaleKeys.doseAmountHint.tr(),
              keyboardType: TextInputType.number,
              filled: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 12.h,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFrequencySelector(
    BuildContext context,
    ValueNotifier<Frequency> selectedFrequency,
  ) {
    return _buildFormCard(
      context: context,
      label: LocaleKeys.frequencyLabel.tr(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: Frequency.values.map((freq) {
          final isSelected = selectedFrequency.value == freq;
          return Padding(
            padding: EdgeInsets.only(left: 8.w),
            child: GestureDetector(
              onTap: () => selectedFrequency.value = freq,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF2E6B3E)
                      : AppPalette.grey100,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  _frequencyLabel(freq),
                    style: context.textStyles.medium16.copyWith(
                    color: isSelected ? AppPalette.white : AppPalette.grey600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _frequencyLabel(Frequency freq) {
    switch (freq) {
      case Frequency.daily:
        return LocaleKeys.frequencyDaily.tr();
      case Frequency.weekly:
        return LocaleKeys.frequencyWeekly.tr();
      case Frequency.asNeeded:
        return LocaleKeys.frequencyAsNeeded.tr();
    }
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

  Widget _buildReminderTimesSection(
    BuildContext context,
    ValueNotifier<List<ReminderTime>> times,
    VoidCallback onAdd,
    void Function(int) onRemove,
    String Function(ReminderTime) formatTime,
  ) {
    return _buildFormCard(
      context: context,
      label: LocaleKeys.reminderTimesLabel.tr(),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              TextButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded, size: 20),
                label: Text(LocaleKeys.addTime.tr()),
                style: TextButton.styleFrom(
                  foregroundColor: AppPalette.primary500,
                  textStyle: context.textStyles.bold18,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          ...times.value.asMap().entries.map((entry) {
            final index = entry.key;
            final time = entry.value;
            return Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: AppPalette.grey100,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => onRemove(index),
                      child: Icon(
                        Icons.close_rounded,
                        color: Colors.red,
                        size: 20.sp,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.access_time_rounded,
                      color: AppPalette.primary500,
                      size: 20.sp,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      formatTime(time),
                      style: context.textStyles.bold16.copyWith(
                        color: AppPalette.black,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      time.hour < 12 ? LocaleKeys.am.tr() : LocaleKeys.pm.tr(),
                      style: context.textStyles.regular16.copyWith(
                        color: AppPalette.grey600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildNotesField(
    BuildContext context,
    TextEditingController controller,
  ) {
    return _buildFormCard(
      context: context,
      label: LocaleKeys.notesLabel.tr(),
      child: CustomTextField(
        controller: controller,
        hint: LocaleKeys.notesHint.tr(),
        maxLines: 3,
        filled: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      ),
    );
  }

  Widget _buildWellnessRitualsCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: const Color(0xFF102A33),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  LocaleKeys.ritualTitle.tr(),
                  style: context.textStyles.bold18.copyWith(
                    color: AppPalette.primary300,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  LocaleKeys.ritualMsg.tr(),
                  textAlign: TextAlign.end,
                  style: context.textStyles.regular16.copyWith(
                    color: AppPalette.white.withValues(alpha: 0.7),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 16.w),
          Container(
            height: 60.r,
            width: 60.r,
            decoration: BoxDecoration(
              color: AppPalette.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: const Icon(
              Icons.auto_awesome_outlined,
              color: Colors.amber,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton(
    BuildContext context,
    bool isLoading,
    TextEditingController nameController,
    TextEditingController doseController,
    TextEditingController notesController,
    ValueNotifier<Frequency> selectedFrequency,
    ValueNotifier<String> selectedDosageUnit,
    ValueNotifier<List<ReminderTime>> reminderTimes,
  ) {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppPalette.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32.r),
          topRight: Radius.circular(32.r),
        ),
        boxShadow: [
          BoxShadow(
            color: AppPalette.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: CustomButton(
        label: LocaleKeys.saveSchedule.tr(),
        onPressed: isLoading
            ? null
            : () async {
                if (nameController.text.trim().isEmpty) {
                  AppToast.error(context, LocaleKeys.medicineNameRequired.tr());
                  return;
                }
                if (doseController.text.trim().isEmpty) {
                  AppToast.error(context, LocaleKeys.doseAmountRequired.tr());
                  return;
                }
                if (reminderTimes.value.isEmpty) {
                  AppToast.error(context, LocaleKeys.reminderTimeRequired.tr());
                  return;
                }
                final now = DateTime.now();
                final medicine = MedicineEntity(
                  id: '',
                  name: nameController.text.trim(),
                  dosage: doseController.text.trim(),
                  dosageUnit: selectedDosageUnit.value,
                  frequency: selectedFrequency.value,
                  reminderTimes: reminderTimes.value,
                  notes: notesController.text.trim().isEmpty
                      ? null
                      : notesController.text.trim(),
                  createdAt: now,
                  updatedAt: now,
                );
                await context.read<MedicineCubit>().addMedicine(medicine);
              },
        icon: Icons.check_circle_outline_rounded,
        iconOnRight: true,
        backgroundColor: AppPalette.primary500,
      ),
    );
  }
}
