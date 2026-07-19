import 'dart:math';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicine_reminder/core/localization/locale_keys.dart';
import 'package:medicine_reminder/core/router/app_navigator.dart';
import 'package:medicine_reminder/core/theme/app_palette.dart';
import 'package:medicine_reminder/core/theme/app_text_styles.dart';
import 'package:medicine_reminder/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:medicine_reminder/features/auth/presentation/cubit/auth_state.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with TickerProviderStateMixin {
  late final AnimationController _mainController;
  late final AnimationController _pulseController;
  late final AnimationController _rotateController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _textOpacity;
  late final Animation<double> _subtitleOpacity;
  late final Animation<double> _loaderOpacity;
  late final Animation<double> _pulseScale;
  late final Animation<double> _rotateAngle;

  @override
  void initState() {
    super.initState();

    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 20000),
    );

    _logoScale = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.3, curve: Curves.easeIn),
      ),
    );

    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.3, 0.6, curve: Curves.easeIn),
      ),
    );

    _subtitleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.5, 0.8, curve: Curves.easeIn),
      ),
    );

    _loaderOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.7, 0.9, curve: Curves.easeIn),
      ),
    );

    _pulseScale = Tween<double>(begin: 1.0, end: 1.4).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _rotateAngle = Tween<double>(begin: 0, end: 2 * pi).animate(
      CurvedAnimation(parent: _rotateController, curve: Curves.linear),
    );

    _mainController.forward();
    _pulseController.repeat(reverse: true);
    _rotateController.repeat();

    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    context.read<AuthCubit>().checkAuth();
  }

  @override
  void dispose() {
    _mainController.dispose();
    _pulseController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state.isAuthenticated) {
          AppNavigator.pushMain(context);
        } else if (state.isUnauthenticated || state.isError) {
          AppNavigator.pushLogin(context);
        }
      },
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF002E3D),
                Color(0xFF004F68),
                Color(0xFF006688),
                Color(0xFF007A99),
              ],
              stops: [0.0, 0.3, 0.7, 1.0],
            ),
          ),
          child: Stack(
            children: [
              // Rotating outer ring
              AnimatedBuilder(
                animation: _rotateAngle,
                builder: (context, child) {
                  return CustomPaint(
                    size: Size(MediaQuery.of(context).size.width, MediaQuery.of(context).size.height),
                    painter: _RotatingRingPainter(
                      angle: _rotateAngle.value,
                      color: AppPalette.white.withValues(alpha: 0.04),
                    ),
                  );
                },
              ),

              // Decorative circles
              Positioned(
                top: -120.h,
                right: -80.w,
                child: _buildDecorativeCircle(300.r, 0.04),
              ),
              Positioned(
                bottom: -150.h,
                left: -100.w,
                child: _buildDecorativeCircle(380.r, 0.03),
              ),
              Positioned(
                top: 200.h,
                left: -60.w,
                child: _buildDecorativeCircle(180.r, 0.03),
              ),

              // Small floating dots
              ..._buildFloatingDots(),

              // Pulse ring behind logo
              Center(
                child: FadeTransition(
                  opacity: _logoOpacity,
                  child: AnimatedBuilder(
                    animation: _pulseScale,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _pulseScale.value,
                        child: Container(
                          width: 140.r,
                          height: 140.r,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppPalette.white.withValues(alpha: 0.1),
                              width: 2,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Main content
              Center(
                child: FadeTransition(
                  opacity: _logoOpacity,
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Logo with glow
                        Container(
                          width: 110.r,
                          height: 110.r,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppPalette.secondary400.withValues(alpha: 0.3),
                                blurRadius: 40,
                                spreadRadius: 8,
                              ),
                            ],
                          ),
                          child: Container(
                            width: 110.r,
                            height: 110.r,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppPalette.white.withValues(alpha: 0.25),
                                  AppPalette.white.withValues(alpha: 0.1),
                                ],
                              ),
                              border: Border.all(
                                color: AppPalette.white.withValues(alpha: 0.2),
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              Icons.medical_services_rounded,
                              size: 52.r,
                              color: AppPalette.white,
                            ),
                          ),
                        ),
                        SizedBox(height: 32.h),

                        // App name
                        FadeTransition(
                          opacity: _textOpacity,
                          child: Text(
                            LocaleKeys.appName.tr(),
                            style: context.textStyles.bold32.copyWith(
                              color: AppPalette.white,
                              letterSpacing: 2.0,
                              height: 1.1,
                            ),
                          ),
                        ),
                        SizedBox(height: 12.h),

                        // Subtitle
                        FadeTransition(
                          opacity: _subtitleOpacity,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 24.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20.r),
                              color: AppPalette.white.withValues(alpha: 0.08),
                            ),
                            child: Text(
                              LocaleKeys.splashSubtitle.tr(),
                              style: context.textStyles.regular14.copyWith(
                                color: AppPalette.white.withValues(alpha: 0.8),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Bottom loader
              Positioned(
                bottom: 60.h,
                left: 0,
                right: 0,
                child: FadeTransition(
                  opacity: _loaderOpacity,
                  child: Column(
                    children: [
                      SizedBox(
                        width: 32.r,
                        height: 32.r,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppPalette.white.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'Loading...',
                        style: context.textStyles.regular12.copyWith(
                          color: AppPalette.white.withValues(alpha: 0.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDecorativeCircle(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppPalette.white.withValues(alpha: opacity),
      ),
    );
  }

  List<Widget> _buildFloatingDots() {
    final random = Random(42);
    return List.generate(12, (i) {
      return Positioned(
        top: random.nextDouble() * MediaQuery.of(context).size.height,
        left: random.nextDouble() * MediaQuery.of(context).size.width,
        child: FadeTransition(
          opacity: _textOpacity,
          child: Container(
            width: (2 + random.nextDouble() * 3).r,
            height: (2 + random.nextDouble() * 3).r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppPalette.white.withValues(alpha: 0.15 + random.nextDouble() * 0.1),
            ),
          ),
        ),
      );
    });
  }
}

class _RotatingRingPainter extends CustomPainter {
  final double angle;
  final Color color;

  _RotatingRingPainter({required this.angle, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.42;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Draw dashed arc
    const dashCount = 60;
    const gap = 0.04;
    const sweep = (2 * pi / dashCount) - gap;

    for (var i = 0; i < dashCount; i++) {
      final startAngle = angle + i * (sweep + gap);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        false,
        paint,
      );
    }

    // Second smaller ring
    final paint2 = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final radius2 = size.width * 0.38;
    for (var i = 0; i < 40; i++) {
      final startAngle = -angle * 0.7 + i * (2 * pi / 40 - 0.05);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius2),
        startAngle,
        2 * pi / 40 - 0.05,
        false,
        paint2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RotatingRingPainter oldDelegate) =>
      oldDelegate.angle != angle;
}