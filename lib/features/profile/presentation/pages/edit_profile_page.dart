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
import 'package:medicine_reminder/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:medicine_reminder/features/auth/presentation/cubit/auth_state.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;

class EditProfilePage extends HookWidget {
  const EditProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final authState = context.watch<AuthCubit>().state;
    final user = authState.isAuthenticated ? authState.user : null;
    final dateFormat = DateFormat.yMMMd(context.locale.languageCode);

    final nameController = useTextEditingController(text: user?.name ?? '');
    final dobController = useTextEditingController(
      text: user?.dateOfBirth != null
          ? dateFormat.format(user!.dateOfBirth!)
          : '',
    );
    final formKey = useMemoized(() => GlobalKey<FormState>());
    final isLoading = useState(false);

    return GradientScaffold(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppAppBar(
          title: LocaleKeys.editProfile.tr(),
          backgroundColor: Colors.transparent,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Form(
              key: formKey,
              child: Column(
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
                        Text(
                          LocaleKeys.editProfile.tr(),
                          style: context.textStyles.bold18,
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          LocaleKeys.editProfile.tr(),
                          style: context.textStyles.regular12.copyWith(
                            color: AppPalette.grey600,
                          ),
                        ),
                        SizedBox(height: 24.h),
                        CustomTextField(
                          controller: nameController,
                          hint: LocaleKeys.fullNameHint.tr(),
                          prefixIcon: const Icon(Icons.person_outline),
                          validator: Validators.required,
                        ),
                        SizedBox(height: 16.h),
                        CustomTextField(
                          controller: dobController,
                          hint: LocaleKeys.dateOfBirthHint.tr(),
                          prefixIcon: const Icon(Icons.calendar_today_outlined),
                          readOnly: true,
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: user?.dateOfBirth ?? DateTime(2000),
                              firstDate: DateTime(1920),
                              lastDate: DateTime.now(),
                            );
                            if (picked != null) {
                              dobController.text = dateFormat.format(picked);
                            }
                          },
                        ),
                        SizedBox(height: 16.h),
                        CustomTextField(
                          controller: TextEditingController(text: user?.email ?? ''),
                          hint: LocaleKeys.emailHint.tr(),
                          prefixIcon: const Icon(Icons.email_outlined),
                          enabled: false,
                        ),
                        SizedBox(height: 24.h),
                        BlocBuilder<AuthCubit, AuthState>(
                          builder: (context, state) {
                            return CustomButton(
                              label: LocaleKeys.saveChangesBtn.tr(),
                              isLoading: isLoading.value,
                              onPressed: () async {
                                if (!formKey.currentState!.validate()) return;
                                isLoading.value = true;
                                try {
                                  final fbUser = fb.FirebaseAuth.instance.currentUser;
                                  if (fbUser != null) {
                                    await fbUser.updateDisplayName(nameController.text.trim());
                                  }
                                  final uid = fbUser?.uid;
                                  if (uid != null) {
                                    DateTime? dob;
                                    if (dobController.text.isNotEmpty) {
                                      dob = dateFormat.parse(dobController.text);
                                    }
                                    await FirebaseFirestore.instance
                                        .collection('users')
                                        .doc(uid)
                                        .update({
                                      'name': nameController.text.trim(),
                                      if (dob != null)
                                        'dateOfBirth': Timestamp.fromDate(dob),
                                    });
                                  }
                                  if (context.mounted) {
                                    context.read<AuthCubit>().refreshUser();
                                    AppToast.success(
                                      context,
                                      LocaleKeys.updateSuccess.tr(),
                                    );
                                    Navigator.pop(context);
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    AppToast.error(context, e.toString());
                                  }
                                } finally {
                                  isLoading.value = false;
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
    );
  }
}