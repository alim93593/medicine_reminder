import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicine_reminder/core/localization/locale_keys.dart';
import 'package:medicine_reminder/core/router/app_navigator.dart';
import 'package:medicine_reminder/core/theme/app_palette.dart';
import 'package:medicine_reminder/core/theme/app_text_styles.dart';
import 'package:medicine_reminder/core/utils/validators.dart';
import 'package:medicine_reminder/core/widgets/app_toast.dart';
import 'package:medicine_reminder/core/widgets/custom_button.dart';
import 'package:medicine_reminder/core/widgets/custom_text_field.dart';
import 'package:medicine_reminder/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:medicine_reminder/features/auth/presentation/cubit/auth_state.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  DateTime? _dateOfBirth;
  late final AnimationController _animController;
  late final Animation<double> _fadeIn;
  late final Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeIn = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _onRegister() async {
    if (!_formKey.currentState!.validate()) return;
    if (_passwordController.text != _confirmPasswordController.text) {
      AppToast.error(context, LocaleKeys.passwordsDontMatch.tr());
      return;
    }
    context.read<AuthCubit>().register(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      name: _nameController.text.trim(),
      dateOfBirth: _dateOfBirth,
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? now.subtract(const Duration(days: 365 * 18)),
      firstDate: now.subtract(const Duration(days: 365 * 120)),
      lastDate: now,
    );
    if (picked != null) setState(() => _dateOfBirth = picked);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state.isAuthenticated) {
          AppToast.success(context, LocaleKeys.registrationSuccess.tr());
          AppNavigator.pushLogin(context);
        } else if (state.isError) {
          AppToast.error(context, state.error ?? '');
        }
      },
      child: BlocSelector<AuthCubit, AuthState, bool>(
        selector: (state) => state.isLoading,
        builder: (context, isLoading) {
          return Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  _buildHeader(context),
                  FadeTransition(
                    opacity: _fadeIn,
                    child: SlideTransition(
                      position: _slideUp,
                      child: _buildForm(context, isLoading),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 60.h,
        bottom: 60.h,
        left: 24.w,
        right: 24.w,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF004F68), Color(0xFF006688), Color(0xFF339AB3)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 80.r,
            height: 80.r,
            decoration: BoxDecoration(
              color: AppPalette.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(22.r),
            ),
            child: const Icon(
              Icons.person_add_rounded,
              size: 44,
              color: AppPalette.white,
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            LocaleKeys.register.tr(),
            style: context.textStyles.bold28.copyWith(color: AppPalette.white),
          ),
          SizedBox(height: 10.h),
          Text(
            LocaleKeys.registerSubtitle.tr(),
            style: context.textStyles.regular16.copyWith(
              color: AppPalette.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(BuildContext context, bool isLoading) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      padding: EdgeInsets.all(28.r),
      decoration: BoxDecoration(
        color: AppPalette.white,
        borderRadius: BorderRadius.circular(32.r),
        boxShadow: [
          BoxShadow(
            color: AppPalette.black.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              LocaleKeys.createAccount.tr(),
              style: context.textStyles.bold22,
            ),
            SizedBox(height: 28.h),
            CustomTextField(
              controller: _nameController,
              label: LocaleKeys.fullNameHint.tr(),
              hint: LocaleKeys.fullNameHint.tr(),
              prefixIcon: const Icon(Icons.person_outlined),
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  Validators.required(v, LocaleKeys.fullNameHint.tr()),
            ),
            SizedBox(height: 18.h),
            CustomTextField(
              controller: _emailController,
              label: LocaleKeys.emailHint.tr(),
              hint: 'example@mail.com',
              keyboardType: TextInputType.emailAddress,
              prefixIcon: const Icon(Icons.email_outlined),
              textInputAction: TextInputAction.next,
              validator: Validators.email,
            ),
            SizedBox(height: 18.h),
            GestureDetector(
              onTap: _pickDate,
              child: AbsorbPointer(
                child: CustomTextField(
                  controller: TextEditingController(
                    text: _dateOfBirth != null
                        ? DateFormat('yyyy/MM/dd').format(_dateOfBirth!)
                        : '',
                  ),
                  label: LocaleKeys.dateOfBirth.tr(),
                  hint: LocaleKeys.dateOfBirthHint.tr(),
                  prefixIcon: const Icon(Icons.calendar_today_rounded),
                  textInputAction: TextInputAction.next,
                ),
              ),
            ),
            SizedBox(height: 18.h),
            CustomTextField(
              controller: _passwordController,
              label: LocaleKeys.passwordHint.tr(),
              hint: '••••••••',
              obscureText: true,
              prefixIcon: const Icon(Icons.lock_outlined),
              textInputAction: TextInputAction.next,
              validator: Validators.password,
            ),
            SizedBox(height: 18.h),
            CustomTextField(
              controller: _confirmPasswordController,
              label: LocaleKeys.confirmPassword.tr(),
              hint: '••••••••',
              obscureText: true,
              prefixIcon: const Icon(Icons.lock_outlined),
              textInputAction: TextInputAction.done,
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return LocaleKeys.confirmPasswordError.tr();
                }
                if (v != _passwordController.text) {
                  return LocaleKeys.passwordsDontMatch.tr();
                }
                return null;
              },
            ),
            SizedBox(height: 28.h),
            CustomButton(
              label: LocaleKeys.register.tr(),
              onPressed: isLoading ? null : _onRegister,
              isLoading: isLoading,
              width: double.infinity,
              height: 56.h,
              fontSize: 18.sp,
            ),
            SizedBox(height: 24.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  LocaleKeys.alreadyHaveAccount.tr(),
                  style: context.textStyles.regular15.copyWith(
                    color: AppPalette.grey600,
                  ),
                ),
                GestureDetector(
                  onTap: () => AppNavigator.pop(context),
                  child: Text(
                    LocaleKeys.login.tr(),
                    style: context.textStyles.bold15.copyWith(
                      color: AppPalette.primary500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
