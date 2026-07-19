import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicine_reminder/core/di/service_locator.dart';
import 'package:medicine_reminder/core/localization/locale_keys.dart';
import 'package:medicine_reminder/core/theme/app_palette.dart';
import 'package:medicine_reminder/features/compliance/presentation/pages/compliance_page.dart';
import 'package:medicine_reminder/features/medicines/presentation/pages/medicines_page.dart';
import 'package:medicine_reminder/features/pharmacy/presentation/cubit/pharmacy_cubit.dart';
import 'package:medicine_reminder/features/pharmacy/presentation/pages/pharmacy_page.dart';
import 'package:medicine_reminder/features/reports/presentation/pages/reports_page.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 2; // Compliance is selected in the image

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Scaffold(
      body: _buildCurrentPage(),
      bottomNavigationBar: Container(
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
        child: ClipRRect(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(32.r),
            topRight: Radius.circular(32.r),
          ),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) => setState(() => _selectedIndex = index),
            backgroundColor: AppPalette.white,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: AppPalette.primary700,
            unselectedItemColor: AppPalette.grey500,
            selectedFontSize: 12.sp,
            unselectedFontSize: 12.sp,
            showUnselectedLabels: true,
            elevation: 0,
            items: [
              _buildNavItem(
                icon: Icons.insert_chart_outlined_rounded,
                label: LocaleKeys.navReports.tr(),
                index: 0,
              ),
              _buildNavItem(
                icon: Icons.local_pharmacy_outlined,
                label: LocaleKeys.navPharmacy.tr(),
                index: 1,
              ),
              _buildNavItem(
                icon: Icons.event_available_rounded,
                label: LocaleKeys.navCompliance.tr(),
                index: 2,
              ),
              _buildNavItem(
                icon: Icons.medication_outlined,
                label: LocaleKeys.navMedicines.tr(),
                index: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentPage() {
    switch (_selectedIndex) {
      case 0: return ReportsPage();
      case 1: return BlocProvider<PharmacyCubit>.value(
        value: sl<PharmacyCubit>(),
        child: const PharmacyPage(),
      );
      case 2: return CompliancePage();
      case 3: return MedicinesPage();
      default: return CompliancePage();
    }
  }

  BottomNavigationBarItem _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    bool isSelected = _selectedIndex == index;
    return BottomNavigationBarItem(
      icon: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: isSelected ? AppPalette.primary50 : Colors.transparent,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Icon(icon, size: 24.sp),
      ),
      label: label,
    );
  }
}
