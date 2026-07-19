import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppTextStyles {
  const AppTextStyles._();

  TextStyle get bold36 => TextStyle(
    fontFamily: _f,
    fontSize: 36.sp,
    fontWeight: FontWeight.w700,
  );
  TextStyle get bold32 => TextStyle(
    fontFamily: _f,
    fontSize: 32.sp,
    fontWeight: FontWeight.w700,
  );
  TextStyle get bold28 => TextStyle(
    fontFamily: _f,
    fontSize: 28.sp,
    fontWeight: FontWeight.w700,
  );
  TextStyle get bold24 => TextStyle(
    fontFamily: _f,
    fontSize: 24.sp,
    fontWeight: FontWeight.w700,
  );
  TextStyle get bold22 => TextStyle(
    fontFamily: _f,
    fontSize: 22.sp,
    fontWeight: FontWeight.w700,
  );
  TextStyle get bold20 => TextStyle(
    fontFamily: _f,
    fontSize: 20.sp,
    fontWeight: FontWeight.w700,
  );
  TextStyle get bold18 => TextStyle(
    fontFamily: _f,
    fontSize: 18.sp,
    fontWeight: FontWeight.w700,
  );
  TextStyle get bold16 => TextStyle(
    fontFamily: _f,
    fontSize: 16.sp,
    fontWeight: FontWeight.w700,
  );
  TextStyle get bold15 => TextStyle(
    fontFamily: _f,
    fontSize: 15.sp,
    fontWeight: FontWeight.w700,
  );
  TextStyle get bold14 => TextStyle(
    fontFamily: _f,
    fontSize: 14.sp,
    fontWeight: FontWeight.w700,
  );
  TextStyle get bold12 => TextStyle(
    fontFamily: _f,
    fontSize: 12.sp,
    fontWeight: FontWeight.w700,
  );
  TextStyle get bold10 => TextStyle(
    fontFamily: _f,
    fontSize: 10.sp,
    fontWeight: FontWeight.w700,
  );
  TextStyle get bold8 => TextStyle(
    fontFamily: _f,
    fontSize: 8.sp,
    fontWeight: FontWeight.w700,
  );

  TextStyle get medium36 => TextStyle(
    fontFamily: _f,
    fontSize: 36.sp,
    fontWeight: FontWeight.w500,
  );
  TextStyle get medium32 => TextStyle(
    fontFamily: _f,
    fontSize: 32.sp,
    fontWeight: FontWeight.w500,
  );
  TextStyle get medium20 => TextStyle(
    fontFamily: _f,
    fontSize: 20.sp,
    fontWeight: FontWeight.w500,
  );
  TextStyle get medium18 => TextStyle(
    fontFamily: _f,
    fontSize: 18.sp,
    fontWeight: FontWeight.w500,
  );
  TextStyle get medium16 => TextStyle(
    fontFamily: _f,
    fontSize: 16.sp,
    fontWeight: FontWeight.w500,
  );
  TextStyle get medium14 => TextStyle(
    fontFamily: _f,
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
  );
  TextStyle get medium12 => TextStyle(
    fontFamily: _f,
    fontSize: 12.sp,
    fontWeight: FontWeight.w500,
  );
  TextStyle get medium10 => TextStyle(
    fontFamily: _f,
    fontSize: 10.sp,
    fontWeight: FontWeight.w500,
  );
  TextStyle get medium8 => TextStyle(
    fontFamily: _f,
    fontSize: 8.sp,
    fontWeight: FontWeight.w500,
  );

  TextStyle get regular36 => TextStyle(
    fontFamily: _f,
    fontSize: 36.sp,
    fontWeight: FontWeight.w400,
  );
  TextStyle get regular32 => TextStyle(
    fontFamily: _f,
    fontSize: 32.sp,
    fontWeight: FontWeight.w400,
  );
  TextStyle get regular20 => TextStyle(
    fontFamily: _f,
    fontSize: 20.sp,
    fontWeight: FontWeight.w400,
  );
  TextStyle get regular18 => TextStyle(
    fontFamily: _f,
    fontSize: 18.sp,
    fontWeight: FontWeight.w400,
  );
  TextStyle get regular16 => TextStyle(
    fontFamily: _f,
    fontSize: 16.sp,
    fontWeight: FontWeight.w400,
  );
  TextStyle get regular15 => TextStyle(
    fontFamily: _f,
    fontSize: 15.sp,
    fontWeight: FontWeight.w400,
  );
  TextStyle get regular14 => TextStyle(
    fontFamily: _f,
    fontSize: 14.sp,
    fontWeight: FontWeight.w400,
  );
  TextStyle get regular12 => TextStyle(
    fontFamily: _f,
    fontSize: 12.sp,
    fontWeight: FontWeight.w400,
  );
  TextStyle get regular10 => TextStyle(
    fontFamily: _f,
    fontSize: 10.sp,
    fontWeight: FontWeight.w400,
  );
  TextStyle get regular8 => TextStyle(
    fontFamily: _f,
    fontSize: 8.sp,
    fontWeight: FontWeight.w400,
  );

  static const _f = 'FreeSerif';
}

extension TextStyleContext on BuildContext {
  AppTextStyles get textStyles => const AppTextStyles._();
}
