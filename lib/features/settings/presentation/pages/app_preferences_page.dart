import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicine_reminder/core/localization/locale_keys.dart';
import 'package:medicine_reminder/core/services/notification_service.dart';
import 'package:medicine_reminder/core/theme/app_palette.dart';
import 'package:medicine_reminder/core/theme/app_text_styles.dart';
import 'package:medicine_reminder/core/widgets/app_bar.dart';
import 'package:medicine_reminder/core/widgets/app_gradient_scaffold.dart';
import 'package:medicine_reminder/core/widgets/custom_button.dart';

class AppPreferencesPage extends StatefulWidget {
  const AppPreferencesPage({super.key});

  @override
  State<AppPreferencesPage> createState() => _AppPreferencesPageState();
}

class _AppPreferencesPageState extends State<AppPreferencesPage> {
  String _selectedLanguage = 'en';
  late bool _notificationsEnabled;

  @override
  void initState() {
    super.initState();
    _notificationsEnabled = NotificationService.doseRemindersEnabled;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _selectedLanguage = context.locale.languageCode;
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppAppBar(
          title: LocaleKeys.appSettings.tr(),
          backgroundColor: Colors.transparent,
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 10.h),
                      _buildHeaderCard(context),
                      SizedBox(height: 24.h),

                      _buildSectionTitle(LocaleKeys.notifications.tr()),
                      SizedBox(height: 12.h),
                      _buildToggleTile(
                        context,
                        title: LocaleKeys.notifications.tr(),
                        subtitle: 'استلام تنبيهات مواعيد الدواء',
                        icon: Icons.notifications_active_outlined,
                        value: _notificationsEnabled,
                        onChanged: (val) {
                          setState(() => _notificationsEnabled = val);
                          NotificationService.setDoseRemindersEnabled(val);
                          NotificationService.setRefillRemindersEnabled(val);
                          NotificationService.setDailySummaryEnabled(val);
                        },
                      ),

                      SizedBox(height: 24.h),

                      _buildSectionTitle(LocaleKeys.language.tr()),
                      SizedBox(height: 12.h),
                      _buildLanguageTile(
                        context,
                        title: 'English',
                        subtitle: LocaleKeys.systemDefault.tr(),
                        icon: Icons.language_rounded,
                        langCode: 'en',
                      ),
                      SizedBox(height: 12.h),
                      _buildLanguageTile(
                        context,
                        title: LocaleKeys.languageArabicName.tr(),
                        subtitle: LocaleKeys.languageArabicDesc.tr(),
                        icon: Icons.translate_rounded,
                        langCode: 'ar',
                      ),

                      SizedBox(height: 32.h),
                      _buildNoteCard(context),
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ),
              _buildSaveButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: context.textStyles.bold14.copyWith(
        color: AppPalette.primary700,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 120.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32.r),
        gradient: const LinearGradient(
          colors: [Color(0xFFE0F2F1), Color(0xFF006688)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10.w,
            top: -10.h,
            child: Icon(
              Icons.settings,
              size: 100.r,
              color: Colors.white.withValues(alpha: 0.1),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(20.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  LocaleKeys.personalization.tr(),
                  style: context.textStyles.medium10.copyWith(
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
                Text(
                  LocaleKeys.chooseYourComfort.tr(),
                  style: context.textStyles.bold18.copyWith(
                    color: AppPalette.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppPalette.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: AppPalette.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: AppPalette.grey100,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Icon(icon, color: AppPalette.primary500),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.textStyles.bold16),
                Text(
                  subtitle,
                  style: context.textStyles.regular12.copyWith(
                    color: AppPalette.grey600,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppPalette.primary500,
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required String langCode,
  }) {
    bool isSelected = _selectedLanguage == langCode;

    return GestureDetector(
      onTap: () => setState(() => _selectedLanguage = langCode),
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: isSelected ? Colors.transparent : AppPalette.white,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(
            color: isSelected ? AppPalette.primary500 : Colors.transparent,
            width: 2.w,
          ),
          boxShadow: [
            if (!isSelected)
              BoxShadow(
                color: AppPalette.black.withValues(alpha: 0.05),
                blurRadius: 10,
              ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: AppPalette.grey100,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Icon(icon, color: AppPalette.primary500),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.textStyles.bold16.copyWith(
                      color: AppPalette.grey900,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: context.textStyles.regular12.copyWith(
                      color: AppPalette.grey600,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 24.r,
              height: 24.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppPalette.primary500
                      : AppPalette.grey300,
                  width: 2.w,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 12.r,
                        height: 12.r,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppPalette.primary500,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppPalette.white,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: Colors.orange[800]),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(LocaleKeys.note.tr(), style: context.textStyles.bold14),
                SizedBox(height: 8.h),
                Text(
                  LocaleKeys.languageNoteMsg.tr(),
                  style: context.textStyles.regular12.copyWith(
                    color: AppPalette.grey700,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.r),
      child: CustomButton(
        label: LocaleKeys.saveChangesBtn.tr(),
        onPressed: () async {
          if (_selectedLanguage != context.locale.languageCode) {
            await context.setLocale(Locale(_selectedLanguage));
          }
        },
        backgroundColor: AppPalette.primary500,
      ),
    );
  }
}
