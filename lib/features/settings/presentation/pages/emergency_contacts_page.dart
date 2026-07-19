import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicine_reminder/core/localization/locale_keys.dart';
import 'package:medicine_reminder/core/theme/app_palette.dart';
import 'package:medicine_reminder/core/theme/app_text_styles.dart';
import 'package:medicine_reminder/core/widgets/app_bar.dart';
import 'package:medicine_reminder/core/widgets/app_gradient_scaffold.dart';
import 'package:medicine_reminder/core/widgets/app_toast.dart';
import 'package:medicine_reminder/features/pharmacy/presentation/cubit/pharmacy_cubit.dart';
import 'package:medicine_reminder/features/pharmacy/presentation/cubit/pharmacy_state.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyContactsPage extends StatefulWidget {
  const EmergencyContactsPage({super.key});

  @override
  State<EmergencyContactsPage> createState() => _EmergencyContactsPageState();
}

class _EmergencyContactsPageState extends State<EmergencyContactsPage> {
  @override
  void initState() {
    super.initState();
    context.read<PharmacyCubit>().loadPharmacies();
  }

  @override
  Widget build(BuildContext context) {
    context.locale;

    return GradientScaffold(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppAppBar(
          title: LocaleKeys.emergencyContacts.tr(),
          backgroundColor: Colors.transparent,
        ),
        body: BlocBuilder<PharmacyCubit, PharmacyState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final pharmacies = state.pharmacies;

            if (pharmacies.isEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.local_hospital_outlined,
                        size: 64.r,
                        color: AppPalette.grey400,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        LocaleKeys.noPharmaciesEmergency.tr(),
                        style: context.textStyles.bold16,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        LocaleKeys.noPharmaciesEmergencyDesc.tr(),
                        style: context.textStyles.regular12.copyWith(
                          color: AppPalette.grey600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.separated(
              padding: EdgeInsets.all(16.r),
              itemCount: pharmacies.length,
              separatorBuilder: (context, index) => SizedBox(height: 12.h),
              itemBuilder: (context, index) {
                final pharmacy = pharmacies[index];
                return Container(
                  decoration: BoxDecoration(
                    color: AppPalette.white,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: AppPalette.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 8.h,
                    ),
                    leading: Container(
                      width: 48.r,
                      height: 48.r,
                      decoration: BoxDecoration(
                        color: AppPalette.primary500.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.local_pharmacy,
                        color: AppPalette.primary500,
                        size: 24.r,
                      ),
                    ),
                    title: Text(
                      pharmacy.name,
                      style: context.textStyles.medium14,
                    ),
                    subtitle: Text(
                      pharmacy.phone,
                      style: context.textStyles.regular12.copyWith(
                        color: AppPalette.grey600,
                      ),
                    ),
                    trailing: IconButton(
                      onPressed: () async {
                        final uri = Uri(scheme: 'tel', path: pharmacy.phone);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri);
                        } else {
                          if (context.mounted) {
                            AppToast.error(
                              context,
                              LocaleKeys.cannotMakeCall.tr(),
                            );
                          }
                        }
                      },
                      icon: Icon(
                        Icons.phone,
                        color: AppPalette.primary500,
                        size: 22.r,
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}