import 'package:flutter/widgets.dart';

class AppLocalization {
  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('ar'),
  ];

  static const Locale fallbackLocale = Locale('en');

  static const String path = 'assets/translations';
  static const bool saveLocale = true;
  static const bool useOnlyLangCode = true;
}
