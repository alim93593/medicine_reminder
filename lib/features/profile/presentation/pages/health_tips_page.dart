import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicine_reminder/core/localization/locale_keys.dart';
import 'package:medicine_reminder/core/router/app_navigator.dart';
import 'package:medicine_reminder/core/theme/app_palette.dart';
import 'package:medicine_reminder/core/theme/app_text_styles.dart';
import 'package:medicine_reminder/core/widgets/app_bar.dart';
import 'package:medicine_reminder/core/widgets/app_gradient_scaffold.dart';

class HealthTipsPage extends StatelessWidget {
  const HealthTipsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppAppBar(
          title: LocaleKeys.wellnessGuidelines.tr(),
          backgroundColor: Colors.transparent,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(20.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  LocaleKeys.healthTipsMainTitle.tr(),
                  style: context.textStyles.bold24.copyWith(
                    color: const Color(0xFF004D66),
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  LocaleKeys.healthTipsSubtitle.tr(),
                  textAlign: TextAlign.end,
                  style: context.textStyles.regular16.copyWith(
                    color: AppPalette.grey600,
                    height: 1.8,
                  ),
                ),
                SizedBox(height: 24.h),
                _buildMainTipCard(context),
                SizedBox(height: 20.h),
                _buildSecondaryTipsGrid(context),
                SizedBox(height: 20.h),
                _buildBottomInfoCard(context),
                SizedBox(height: 20.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainTipCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: AppPalette.white,
        borderRadius: BorderRadius.circular(32.r),
        boxShadow: [
          BoxShadow(
            color: AppPalette.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.all(10.r),
                decoration: const BoxDecoration(
                  color: Color(0xFFE3F2FD),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.water_drop_outlined,
                  color: Colors.blue,
                ),
              ),
              const Icon(Icons.spa_outlined, color: AppPalette.primary100),
            ],
          ),
          SizedBox(height: 16.h),
          Text(LocaleKeys.hydrateTitle.tr(), style: context.textStyles.bold18),
          SizedBox(height: 8.h),
          Text(
            LocaleKeys.hydrateTitleDesc.tr(),
            textAlign: TextAlign.end,
            style: context.textStyles.regular16.copyWith(
              color: AppPalette.grey700,
              height: 1.8,
            ),
          ),
          SizedBox(height: 16.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            alignment: WrapAlignment.end,
            children: [
              _buildChip(
                context,
                LocaleKeys.hydrateDetail.tr(),
                AppPalette.grey100,
                AppPalette.grey700,
              ),
              _buildChip(
                context,
                LocaleKeys.smartReminder.tr(),
                AppPalette.grey100,
                AppPalette.grey700,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSecondaryTipsGrid(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSmallCard(
                context,
                title: LocaleKeys.vitaminDTitle.tr(),
                desc: LocaleKeys.vitaminDDesc.tr(),
                icon: Icons.wb_sunny_outlined,
                iconColor: Colors.orange,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _buildSmallCard(
                context,
                title: LocaleKeys.movementTitle.tr(),
                desc: LocaleKeys.movementDesc.tr(),
                icon: Icons.directions_walk_outlined,
                iconColor: Colors.green,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: _buildSmallCard(
                context,
                title: LocaleKeys.balancedDietTitle.tr(),
                desc: LocaleKeys.balancedDietDesc.tr(),
                icon: Icons.restaurant_outlined,
                iconColor: Colors.teal,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _buildSmallCard(
                context,
                title: LocaleKeys.stressManagementTitle.tr(),
                desc: LocaleKeys.stressManagementDesc.tr(),
                icon: Icons.self_improvement_outlined,
                iconColor: Colors.purple,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSmallCard(
    BuildContext context, {
    required String title,
    required String desc,
    required IconData icon,
    required Color iconColor,
  }) {
    return SizedBox(
      height: 280.h,
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: AppPalette.white,
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: iconColor),
            SizedBox(height: 12.h),
            Text(
              title,
              style: context.textStyles.bold18,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 4.h),
            Expanded(
              child: Text(
                desc,
                textAlign: TextAlign.center,
                style: context.textStyles.regular16.copyWith(
                  color: AppPalette.grey600,
                  height: 1.6,
                ),
                // maxLines: 4,
                // overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomInfoCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: AppPalette.white,
        borderRadius: BorderRadius.circular(32.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            LocaleKeys.doseAwarenessTitle.tr(),
            style: context.textStyles.bold18,
            textAlign: TextAlign.end,
          ),
          SizedBox(height: 8.h),
          Text(
            LocaleKeys.doseAwarenessDesc.tr(),
            textAlign: TextAlign.end,
            style: context.textStyles.regular16.copyWith(
              height: 1.8,
              color: AppPalette.grey700,
            ),
          ),
          TextButton(
            onPressed: () => AppNavigator.pushDoseAwarenessDetail(context),
            child: Text(
              LocaleKeys.readMore.tr(),
              style: context.textStyles.medium16.copyWith(
                color: AppPalette.primary500,
              ),
            ),
          ),
          SizedBox(height: 16.h),
          Container(
            height: 120.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF102A33),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: const Center(
              child: Icon(
                Icons.psychology_outlined,
                color: Colors.blue,
                size: 40,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(
    BuildContext context,
    String label,
    Color bg,
    Color textColor,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        label,
        style: context.textStyles.regular14.copyWith(color: textColor),
      ),
    );
  }
}
