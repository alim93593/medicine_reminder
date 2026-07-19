import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicine_reminder/core/localization/locale_keys.dart';
import 'package:medicine_reminder/core/router/route_names.dart';
import 'package:medicine_reminder/core/theme/app_palette.dart';
import 'package:medicine_reminder/core/theme/app_text_styles.dart';
import 'package:medicine_reminder/core/widgets/app_bar.dart';
import 'package:medicine_reminder/core/widgets/app_empty_state.dart';
import 'package:medicine_reminder/core/widgets/app_error_widget.dart';
import 'package:medicine_reminder/core/widgets/app_gradient_scaffold.dart';
import 'package:medicine_reminder/core/widgets/app_shimmer.dart';
import 'package:medicine_reminder/core/widgets/app_toast.dart';
import 'package:medicine_reminder/core/widgets/custom_button.dart';
import 'package:medicine_reminder/core/widgets/custom_text_field.dart';
import 'package:medicine_reminder/features/pharmacy/domain/entities/pharmacy_entity.dart';
import 'package:medicine_reminder/features/pharmacy/presentation/cubit/pharmacy_cubit.dart';
import 'package:medicine_reminder/features/pharmacy/presentation/cubit/pharmacy_state.dart';
import 'package:url_launcher/url_launcher.dart';

class PharmacyPage extends HookWidget {
  const PharmacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final searchController = useTextEditingController();

    useEffect(() {
      context.read<PharmacyCubit>().loadPharmacies();
      return null;
    }, []);

    return GradientScaffold(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppAppBar(
          title: LocaleKeys.navPharmacy.tr(),
          backgroundColor: Colors.transparent,
          showLeading: false,
          actions: [
            IconButton(
              onPressed: () {
                Navigator.pushNamed(context, RouteNames.addPharmacy);
              },
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              _buildSearchSection(context, searchController),
              Expanded(
                child: BlocConsumer<PharmacyCubit, PharmacyState>(
                  listener: (context, state) {
                    if (state.isError) {
                      AppToast.error(context, state.error?.tr() ?? '');
                    }
                  },
                  builder: (context, state) {
                    if (state.isLoading) {
                      return _buildLoading();
                    }
                    if (state.isError) {
                      return AppErrorWidget(
                        message: state.error?.tr() ?? '',
                        onRetry: () =>
                            context.read<PharmacyCubit>().loadPharmacies(),
                      );
                    }
                    final pharmacies = state.pharmacies;
                    final featuredPharmacy =
                        pharmacies.length >= 3 ? pharmacies[Random().nextInt(pharmacies.length)] : null;
                    return SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 20.h),
                          _buildPromoBanner(context, pharmacies.length),
                          SizedBox(height: 24.h),
                          if (pharmacies.isEmpty)
                            AppEmptyState(
                              icon: Icons.local_pharmacy_outlined,
                              title: LocaleKeys.noPharmaciesTitle.tr(),
                              subtitle: LocaleKeys.noPharmaciesSubtitle.tr(),
                            )
                          else ...[
                            _buildPharmacyCard(context, pharmacies.first),
                            if (pharmacies.length > 1) ...[
                              SizedBox(height: 16.h),
                              _buildSeeAllButton(context, pharmacies.length),
                            ],
                          ],
                          if (featuredPharmacy != null) ...[
                            SizedBox(height: 24.h),
                            _buildFeaturedCard(context, featuredPharmacy),
                          ],
                          SizedBox(height: 32.h),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchSection(
    BuildContext context,
    TextEditingController searchController,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        children: [
          CustomTextField(
            controller: searchController,
            hint: LocaleKeys.searchPharmacyHint.tr(),
            prefixIcon: const Icon(Icons.search_rounded),
            filled: true,
            readOnly: true,
            onTap: () {
              Navigator.pushNamed(context, RouteNames.allPharmacies);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPromoBanner(BuildContext context, int pharmacyCount) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: const Color(0xFF102A33),
        borderRadius: BorderRadius.circular(32.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: AppPalette.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  LocaleKeys.nearbyPharmacies.tr(args: ['$pharmacyCount']),
                  style: context.textStyles.medium14.copyWith(
                    color: AppPalette.white,
                  ),
                ),
              ),
              const Icon(Icons.auto_awesome, color: Colors.amber),
            ],
          ),
          SizedBox(height: 16.h),
          Text(
            LocaleKeys.getMedicinesNow.tr(),
            style: context.textStyles.bold18.copyWith(color: AppPalette.white),
          ),
          SizedBox(height: 8.h),
          Text(
            LocaleKeys.deliveryAvailable247.tr(),
            textAlign: TextAlign.end,
            style: context.textStyles.regular14.copyWith(
              color: AppPalette.white.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPharmacyCard(BuildContext context, PharmacyEntity pharmacy) {
    return Container(
      padding: EdgeInsets.all(20.r),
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
          Column(
            children: [
              Container(
                padding: EdgeInsets.all(10.r),
                decoration: const BoxDecoration(
                  color: Color(0xFFE3F2FD),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.navigation_outlined,
                  color: Colors.blue,
                  size: 20,
                ),
              ),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10.w,
                  vertical: 4.h,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  LocaleKeys.openNow.tr(),
                  style: context.textStyles.medium14.copyWith(
                    color: Colors.green,
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              Text(pharmacy.name, style: context.textStyles.bold16),
              SizedBox(height: 4.h),
              Text(
                pharmacy.address,
                style: context.textStyles.regular14.copyWith(
                  color: AppPalette.grey600,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                pharmacy.phone,
                style: context.textStyles.regular14.copyWith(
                  color: AppPalette.grey600,
                ),
              ),
            ],
          ),
          SizedBox(width: 16.w),
          Icon(
            Icons.local_pharmacy,
            color: AppPalette.primary500,
            size: 28.sp,
          ),
        ],
      ),
    );
  }

  Widget _buildSeeAllButton(BuildContext context, int count) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, RouteNames.allPharmacies);
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 14.h),
        decoration: BoxDecoration(
          color: AppPalette.primary50,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: AppPalette.primary500.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              LocaleKeys.seeAllPharmacies.tr(args: ['$count']),
              style: context.textStyles.medium14.copyWith(
                color: AppPalette.primary700,
              ),
            ),
            SizedBox(width: 8.w),
            Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: AppPalette.primary700,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedCard(BuildContext context, PharmacyEntity pharmacy) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: const Color(0xFF102A33),
        borderRadius: BorderRadius.circular(32.r),
      ),
      child: Column(
        children: [
          Container(
            height: 120.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppPalette.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Center(
              child: Icon(
                Icons.local_pharmacy_outlined,
                color: AppPalette.primary500,
                size: 60.sp,
              ),
            ),
          ),
          SizedBox(height: 20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                LocaleKeys.featuredPharmacy.tr(),
                style: context.textStyles.medium14.copyWith(
                  color: Colors.green,
                ),
              ),
              SizedBox(width: 4.w),
              const Icon(Icons.check_circle, color: Colors.green, size: 14),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            pharmacy.name,
            style: context.textStyles.bold20.copyWith(color: AppPalette.white),
          ),
          SizedBox(height: 8.h),
          Text(
            pharmacy.address,
            textAlign: TextAlign.end,
            style: context.textStyles.regular14.copyWith(
              color: AppPalette.white.withValues(alpha: 0.7),
              height: 1.5,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            pharmacy.phone,
            textAlign: TextAlign.end,
            style: context.textStyles.regular14.copyWith(
              color: AppPalette.white.withValues(alpha: 0.7),
            ),
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  label: LocaleKeys.callNow.tr(),
                  onPressed: () async {
                    final phone = pharmacy.phone.replaceAll(RegExp(r'[^0-9+]'), '');
                    final uri = Uri(scheme: 'tel', path: phone);
                    try {
                      await launchUrl(uri);
                    } catch (e) {
                      if (context.mounted) {
                        AppToast.error(context, LocaleKeys.errorGeneric.tr());
                      }
                    }
                  },
                  height: 44.h,
                  fontSize: 14.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: CustomButton(
                  label: LocaleKeys.moreDetails.tr(),
                  onPressed: () async {
                    Navigator.pushNamed(context, RouteNames.allPharmacies);
                  },
                  height: 44.h,
                  fontSize: 14.sp,
                  icon: Icons.arrow_forward_ios_rounded,
                  iconOnRight: true,
                  variant: ButtonVariant.outlined,
                  borderColor: AppPalette.white,
                  foregroundColor: AppPalette.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        children: [
          SizedBox(height: 20.h),
          AppShimmer(
            isLoading: true,
            child: Container(
              height: 140.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32.r),
              ),
            ),
          ),
          SizedBox(height: 24.h),
          AppShimmer(
            isLoading: true,
            child: Container(
              height: 100.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.r),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
