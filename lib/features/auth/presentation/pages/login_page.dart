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

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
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
    _emailController.dispose();
    _passwordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _onLogin() async {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state.isAuthenticated) {
          AppNavigator.pushMain(context);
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
          colors: [
            Color(0xFF004F68),
            Color(0xFF006688),
            Color(0xFF339AB3),
          ],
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
              Icons.medication_liquid_rounded,
              size: 44,
              color: AppPalette.white,
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            LocaleKeys.appName.tr(),
            style: context.textStyles.bold28.copyWith(
              color: AppPalette.white,
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            LocaleKeys.loginSubtitle.tr(),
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
              LocaleKeys.welcomeBack.tr(),
              style: context.textStyles.bold22,
            ),
            SizedBox(height: 28.h),
            CustomTextField(
              controller: _emailController,
              label: LocaleKeys.emailHint.tr(),
              hint: 'example@mail.com',
              keyboardType: TextInputType.emailAddress,
              prefixIcon: const Icon(Icons.email_outlined),
              validator: Validators.email,
            ),
            SizedBox(height: 18.h),
            CustomTextField(
              controller: _passwordController,
              label: LocaleKeys.passwordHint.tr(),
              hint: '••••••••',
              obscureText: true,
              prefixIcon: const Icon(Icons.lock_outlined),
              validator: Validators.password,
            ),
            SizedBox(height: 8.h),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                ),
                child: Text(
                  LocaleKeys.forgotPassword.tr(),
                  style: context.textStyles.regular14.copyWith(
                    color: AppPalette.primary500,
                  ),
                ),
              ),
            ),
            SizedBox(height: 24.h),
            CustomButton(
              label: LocaleKeys.login.tr(),
              onPressed: isLoading ? null : _onLogin,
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
                  LocaleKeys.dontHaveAccount.tr(),
                  style: context.textStyles.regular15.copyWith(
                    color: AppPalette.grey600,
                  ),
                ),
                GestureDetector(
                  onTap: () => AppNavigator.pushRegister(context),
                  child: Text(
                    LocaleKeys.register.tr(),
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
