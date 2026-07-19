import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class AppStatusBarConfig extends HookWidget {
  final Widget child;
  final Color? statusBarColor;
  final Brightness? statusBarBrightness;
  final Brightness? statusBarIconBrightness;
  final Color? navigationBarColor;

  const AppStatusBarConfig({
    super.key,
    required this.child,
    this.statusBarColor,
    this.statusBarBrightness,
    this.statusBarIconBrightness,
    this.navigationBarColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final overlayStyle = useMemoized(
      () => SystemUiOverlayStyle(
        statusBarColor:
            statusBarColor ??
            (isDark ? Colors.transparent : Colors.transparent),
        statusBarBrightness:
            statusBarBrightness ??
            (isDark ? Brightness.dark : Brightness.light),
        statusBarIconBrightness:
            statusBarIconBrightness ??
            (isDark ? Brightness.light : Brightness.dark),
        systemNavigationBarColor:
            navigationBarColor ?? Theme.of(context).colorScheme.surface,
        systemNavigationBarIconBrightness: isDark
            ? Brightness.light
            : Brightness.dark,
      ),
      [isDark, statusBarColor, statusBarBrightness, statusBarIconBrightness],
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: child,
    );
  }
}
