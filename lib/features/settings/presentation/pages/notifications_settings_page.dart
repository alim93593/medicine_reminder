import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicine_reminder/core/localization/locale_keys.dart';
import 'package:medicine_reminder/core/services/notification_service.dart';
import 'package:medicine_reminder/core/theme/app_palette.dart';
import 'package:medicine_reminder/core/theme/app_text_styles.dart';
import 'package:medicine_reminder/core/widgets/app_bar.dart';
import 'package:medicine_reminder/core/widgets/app_gradient_scaffold.dart';

class NotificationsSettingsPage extends StatefulWidget {
  const NotificationsSettingsPage({super.key});

  @override
  State<NotificationsSettingsPage> createState() =>
      _NotificationsSettingsPageState();
}

class _NotificationsSettingsPageState extends State<NotificationsSettingsPage> {
  late bool _doseReminders;
  late bool _refillReminders;
  late bool _dailySummary;

  @override
  void initState() {
    super.initState();
    _doseReminders = NotificationService.doseRemindersEnabled;
    _refillReminders = NotificationService.refillRemindersEnabled;
    _dailySummary = NotificationService.dailySummaryEnabled;
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppAppBar(
          title: LocaleKeys.notifications.tr(),
          backgroundColor: Colors.transparent,
        ),
        body: SafeArea(
          child: ListView(
            padding: EdgeInsets.all(20.r),
            children: [
              _buildSwitchTile(
                'تنبيهات الجرعات',
                'استلام إشعار عند حلول موعد تناول الدواء',
                _doseReminders,
                (val) {
                  setState(() => _doseReminders = val);
                  NotificationService.setDoseRemindersEnabled(val);
                  if (!val) {
                    NotificationService.cancelAll();
                  }
                },
              ),
              SizedBox(height: 12.h),
              _buildSwitchTile(
                'تنبيهات إعادة التعبئة',
                'تذكيرك عندما يقترب الدواء من الانتهاء',
                _refillReminders,
                (val) {
                  setState(() => _refillReminders = val);
                  NotificationService.setRefillRemindersEnabled(val);
                },
              ),
              SizedBox(height: 12.h),
              _buildSwitchTile(
                'الملخص اليومي',
                'تقرير يومي عن مدى التزامك بالجرعات',
                _dailySummary,
                (val) {
                  setState(() => _dailySummary = val);
                  NotificationService.setDailySummaryEnabled(val);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppPalette.white,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(title, style: context.textStyles.bold16),
                Text(
                  subtitle,
                  textAlign: TextAlign.end,
                  style: context.textStyles.regular12.copyWith(
                    color: AppPalette.grey600,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 16.w),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppPalette.primary500,
          ),
        ],
      ),
    );
  }
}