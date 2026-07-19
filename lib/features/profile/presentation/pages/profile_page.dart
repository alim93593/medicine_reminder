import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicine_reminder/core/localization/locale_keys.dart';
import 'package:medicine_reminder/core/router/app_navigator.dart';
import 'package:medicine_reminder/core/theme/app_palette.dart';
import 'package:medicine_reminder/core/widgets/app_bar.dart';
import 'package:medicine_reminder/core/widgets/app_gradient_scaffold.dart';
import 'package:medicine_reminder/core/widgets/custom_button.dart';
import 'package:medicine_reminder/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:medicine_reminder/features/auth/presentation/cubit/auth_state.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final user = state.isAuthenticated ? state.user : null;
        return GradientScaffold(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppAppBar(
              title: LocaleKeys.profile.tr(),
              backgroundColor: Colors.transparent,
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20.r),
                child: Column(
                  children: [
                    _buildProfileHeader(context, user),
                    SizedBox(height: 24.h),
                    _buildAdherenceRateCard(context),
                    SizedBox(height: 32.h),
                    _buildSettingsSection(context),
                    SizedBox(height: 32.h),
                    _buildLogoutButton(context),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileHeader(BuildContext context, dynamic user) {
    final name = user?.name ?? LocaleKeys.profileName.tr();
    final email = user?.email ?? '';
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: AppPalette.white,
        borderRadius: BorderRadius.circular(32.r),
        boxShadow: [
          BoxShadow(
            color: AppPalette.black.withValues(alpha: 0.05),
            blurRadius: 15,
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                padding: EdgeInsets.all(4.r),
                decoration: const BoxDecoration(
                  color: AppPalette.primary100,
                  shape: BoxShape.circle,
                ),
                child: CircleAvatar(
                  radius: 50.r,
                  backgroundColor: AppPalette.white,
                  child: Icon(
                    Icons.person_outline_rounded,
                    size: 60.r,
                    color: AppPalette.primary300,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E6B3E),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  LocaleKeys.premiumMember.tr(),
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w500,
                    color: AppPalette.white,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Text(
            name,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: AppPalette.grey900,
            ),
          ),
          Text(
            email,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
              color: AppPalette.grey600,
            ),
          ),
          SizedBox(height: 20.h),
          CustomButton(
            label: LocaleKeys.editProfile.tr(),
            onPressed: () async {},
            width: 180.w,
            height: 44.h,
            fontSize: 14.sp,
          ),
        ],
      ),
    );
  }

  Widget _buildAdherenceRateCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F5),
        borderRadius: BorderRadius.circular(32.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              LocaleKeys.dailyAdherenceRate.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: AppPalette.grey700,
              ),
            ),
          ),
          SizedBox(
            height: 80.r,
            width: 80.r,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: 0.94,
                  strokeWidth: 8.r,
                  color: const Color(0xFF2E6B3E),
                  backgroundColor: AppPalette.white,
                  strokeCap: StrokeCap.round,
                ),
                Text(
                  '94%',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          LocaleKeys.settingsLinks.tr(),
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: AppPalette.grey400,
          ),
        ),
        SizedBox(height: 16.h),
        _buildSettingsTile(
          context,
          title: LocaleKeys.emergencyContacts.tr(),
          subtitle: LocaleKeys.manageTrustedContacts.tr(),
          icon: Icons.contact_emergency_outlined,
          iconColor: Colors.red,
          onTap: () => AppNavigator.pushEmergencyContacts(context),
        ),
        _buildSettingsTile(
          context,
          title: LocaleKeys.pharmacySettings.tr(),
          subtitle: LocaleKeys.pharmacySettingsDesc.tr(),
          icon: Icons.local_pharmacy_outlined,
          iconColor: Colors.blue,
          onTap: () => AppNavigator.pushPharmacySettings(context),
        ),
        _buildSettingsTile(
          context,
          title: LocaleKeys.healthTips.tr(),
          subtitle: LocaleKeys.healthTipsDesc.tr(),
          icon: Icons.lightbulb_outline_rounded,
          iconColor: Colors.green,
          onTap: () => AppNavigator.pushHealthTips(context),
        ),
        _buildSettingsTile(
          context,
          title: LocaleKeys.appSettings.tr(),
          subtitle: LocaleKeys.appSettingsDesc.tr(),
          icon: Icons.settings_outlined,
          iconColor: AppPalette.grey500,
          onTap: () => AppNavigator.pushSettings(context),
        ),
      ],
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: AppPalette.white,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 14,
              color: AppPalette.grey300,
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w400,
                    color: AppPalette.grey500,
                  ),
                ),
              ],
            ),
            SizedBox(width: 16.w),
            Container(
              padding: EdgeInsets.all(10.r),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: iconColor, size: 20.sp),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return GestureDetector(
      onTap: () => _confirmSignOut(context),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F3F5),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.logout_rounded, color: Colors.red),
            SizedBox(width: 8.w),
            Text(
              LocaleKeys.logout.tr(),
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(LocaleKeys.signOutConfirmTitle.tr()),
        content: Text(LocaleKeys.signOutConfirmMessage.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              LocaleKeys.cancel.tr(),
              style: const TextStyle(color: AppPalette.grey500),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthCubit>().signOut();
            },
            child: Text(
              LocaleKeys.signOut.tr(),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
