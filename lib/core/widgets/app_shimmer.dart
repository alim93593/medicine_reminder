import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shimmer/shimmer.dart';

class AppShimmer extends HookWidget {
  final bool isLoading;
  final Widget child;
  final Color? baseColor;
  final Color? highlightColor;

  const AppShimmer({
    super.key,
    required this.isLoading,
    required this.child,
    this.baseColor,
    this.highlightColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final colors = useMemoized(
      () => (
        base: baseColor ?? (isDark ? Colors.grey[800]! : Colors.grey[300]!),
        highlight:
            highlightColor ?? (isDark ? Colors.grey[700]! : Colors.grey[100]!),
      ),
      [isDark, baseColor, highlightColor],
    );

    if (!isLoading) return child;

    return Shimmer.fromColors(
      baseColor: colors.base,
      highlightColor: colors.highlight,
      child: child,
    );
  }
}
