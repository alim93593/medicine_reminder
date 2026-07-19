import 'package:flutter/material.dart';

import '../theme/app_palette.dart';

class GradientScaffold extends StatelessWidget {
  final Widget child;
  final List<Color>? gradientColors;
  final List<double>? stops;
  final AlignmentGeometry begin;
  final AlignmentGeometry end;

  const GradientScaffold({
    super.key,
    required this.child,
    this.gradientColors,
    this.stops,
    this.begin = Alignment.topCenter,
    this.end = Alignment.bottomCenter,
  });

  @override
  Widget build(BuildContext context) {
    // The general background style (Light Gradient)
    final resolvedColors =
        gradientColors ??
        [
          const Color(0xFFE0F2F9), // Very light blue
          const Color(0xFFF2F4F5), // App background color
          AppPalette.white,
        ];
    final gradientStops = stops ?? [0.0, 0.4, 1.0];

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: begin,
          end: end,
          colors: resolvedColors,
          stops: gradientStops,
        ),
      ),
      child: child,
    );
  }
}
