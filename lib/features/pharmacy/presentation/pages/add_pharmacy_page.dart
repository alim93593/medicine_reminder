import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicine_reminder/core/localization/locale_keys.dart';
import 'package:medicine_reminder/core/theme/app_palette.dart';
import 'package:medicine_reminder/core/theme/app_text_styles.dart';
import 'package:medicine_reminder/core/utils/validators.dart';
import 'package:medicine_reminder/core/widgets/app_bar.dart';
import 'package:medicine_reminder/core/widgets/app_gradient_scaffold.dart';
import 'package:medicine_reminder/core/widgets/app_toast.dart';
import 'package:medicine_reminder/core/widgets/custom_button.dart';
import 'package:medicine_reminder/core/widgets/custom_text_field.dart';
import 'package:medicine_reminder/features/pharmacy/domain/entities/pharmacy_entity.dart';
import 'package:medicine_reminder/features/pharmacy/presentation/cubit/pharmacy_cubit.dart';
import 'package:medicine_reminder/features/pharmacy/presentation/cubit/pharmacy_state.dart';

class AddPharmacyPage extends HookWidget {
  const AddPharmacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final nameController = useTextEditingController();
    final addressController = useTextEditingController();
    final phoneController = useTextEditingController();
    final formKey = useMemoized(() => GlobalKey<FormState>());

    return GradientScaffold(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppAppBar(
          title: LocaleKeys.addPharmacy.tr(),
          backgroundColor: Colors.transparent,
        ),
        body: BlocListener<PharmacyCubit, PharmacyState>(
          listener: (context, state) {
            if (state.isSuccess) {
              AppToast.success(context, LocaleKeys.pharmacyAddedSuccess.tr());
              Navigator.pop(context);
            } else if (state.isError) {
              AppToast.error(context, state.error!.tr());
            }
          },
          child: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(24.r),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: EdgeInsets.all(12.r),
                            decoration: const BoxDecoration(
                              color: Color(0xFFE3F2FD),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.local_pharmacy,
                              color: AppPalette.primary500,
                              size: 28.sp,
                            ),
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            LocaleKeys.pharmacyInfo.tr(),
                            style: context.textStyles.bold18,
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            LocaleKeys.pharmacyInfoDesc.tr(),
                            style: context.textStyles.regular14.copyWith(
                              color: AppPalette.grey600,
                            ),
                          ),
                          SizedBox(height: 24.h),
                          CustomTextField(
                            controller: nameController,
                            hint: LocaleKeys.pharmacyNameHint.tr(),
                            prefixIcon: const Icon(Icons.store_outlined),
                            validator: Validators.required,
                          ),
                          SizedBox(height: 16.h),
                          CustomTextField(
                            controller: addressController,
                            hint: LocaleKeys.pharmacyAddressHint.tr(),
                            prefixIcon: const Icon(Icons.location_on_outlined),
                            validator: Validators.required,
                          ),
                          SizedBox(height: 16.h),
                          CustomTextField(
                            controller: phoneController,
                            hint: LocaleKeys.pharmacyPhoneHint.tr(),
                            prefixIcon: const Icon(Icons.phone_outlined),
                            keyboardType: TextInputType.phone,
                            validator: Validators.phone,
                          ),
                          SizedBox(height: 24.h),
                          BlocBuilder<PharmacyCubit, PharmacyState>(
                            builder: (context, state) {
                              return CustomButton(
                                label: LocaleKeys.savePharmacy.tr(),
                                isLoading: state.isLoading,
                                onPressed: () async {
                                  if (formKey.currentState!.validate()) {
                                    final now = DateTime.now();
                                    final pharmacy = PharmacyEntity(
                                      id: '',
                                      name: nameController.text.trim(),
                                      address: addressController.text.trim(),
                                      phone: phoneController.text.trim(),
                                      createdAt: now,
                                      updatedAt: now,
                                    );
                                    await context
                                        .read<PharmacyCubit>()
                                        .addPharmacy(pharmacy);
                                  }
                                },
                                height: 52.h,
                                fontSize: 16.sp,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
