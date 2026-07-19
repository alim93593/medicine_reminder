import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicine_reminder/core/localization/locale_keys.dart';
import 'package:medicine_reminder/core/theme/app_palette.dart';
import 'package:medicine_reminder/core/theme/app_text_styles.dart';
import 'package:medicine_reminder/core/widgets/app_bar.dart';
import 'package:medicine_reminder/core/widgets/app_gradient_scaffold.dart';

class DoseAwarenessDetailPage extends StatelessWidget {
  const DoseAwarenessDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppAppBar(
          title: LocaleKeys.doseAwarenessTitle.tr(),
          backgroundColor: Colors.transparent,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(20.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildParagraph(context, LocaleKeys.doseAwarenessDetailP1.tr()),
                SizedBox(height: 20.h),
                _buildParagraph(context, LocaleKeys.doseAwarenessDetailP2.tr()),
                SizedBox(height: 20.h),
                _buildParagraph(context, LocaleKeys.doseAwarenessDetailP3.tr()),
                SizedBox(height: 20.h),
                _buildParagraph(context, LocaleKeys.doseAwarenessDetailP4.tr()),
                SizedBox(height: 20.h),
                _buildParagraph(context, LocaleKeys.doseAwarenessDetailP5.tr()),
                SizedBox(height: 40.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildParagraph(BuildContext context, String text) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppPalette.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: AppPalette.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        text,
        textAlign: TextAlign.end,
        style: context.textStyles.regular16.copyWith(
          color: AppPalette.grey800,
          height: 1.8,
        ),
      ),
    );
  }
}
