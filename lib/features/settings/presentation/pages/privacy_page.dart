import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicine_reminder/core/localization/locale_keys.dart';
import 'package:medicine_reminder/core/theme/app_palette.dart';
import 'package:medicine_reminder/core/theme/app_text_styles.dart';
import 'package:medicine_reminder/core/widgets/app_bar.dart';
import 'package:medicine_reminder/core/widgets/app_gradient_scaffold.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppAppBar(
          title: LocaleKeys.accountPrivacy.tr(),
          backgroundColor: Colors.transparent,
        ),
        body: SafeArea(
          child: ListView(
            padding: EdgeInsets.all(20.r),
            children: [
              _buildPrivacyTile(
                context,
                title: 'تشفير البيانات',
                subtitle: 'بياناتك الصحية مشفرة بالكامل ومحفوظة بشكل آمن.',
                icon: Icons.lock_outline_rounded,
              ),
              SizedBox(height: 12.h),
              _buildPrivacyTile(
                context,
                title: 'الوصول للموقع',
                subtitle: 'يتم استخدام الموقع فقط للعثور على أقرب صيدليات.',
                icon: Icons.location_on_outlined,
              ),
              SizedBox(height: 12.h),
              _buildPrivacyTile(
                context,
                title: 'مشاركة البيانات',
                subtitle: 'نحن لا نشارك بياناتك مع أي طرف ثالث تحت أي ظرف.',
                icon: Icons.share_outlined,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrivacyTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppPalette.white,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: AppPalette.primary50,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Icon(icon, color: AppPalette.primary500),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(title, style: context.textStyles.bold16),
                SizedBox(height: 4.h),
                Text(
                  subtitle,
                  textAlign: TextAlign.end,
                  style: context.textStyles.regular12.copyWith(
                    color: AppPalette.grey600,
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
}
