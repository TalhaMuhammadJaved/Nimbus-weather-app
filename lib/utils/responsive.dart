import 'package:flutter/material.dart';

class Responsive {
  static double width(BuildContext context) => MediaQuery.sizeOf(context).width;
  static double height(BuildContext context) => MediaQuery.sizeOf(context).height;

  static bool isCompactPhone(BuildContext context) => width(context) < 360;
  static bool isTablet(BuildContext context) => width(context) >= 600;
  static bool isDesktop(BuildContext context) => width(context) >= 960;

  static double horizontalPadding(BuildContext context) {
    final w = width(context);
    if (w < 360) return 16;
    if (w < 600) return 24;
    if (w < 960) return 32;
    return 40;
  }

  static double maxContentWidth(BuildContext context) {
    final w = width(context);
    if (w >= 1100) return 1040;
    if (w >= 600) return 720;
    return double.infinity;
  }

  static int gridColumns(BuildContext context) {
    final w = width(context);
    if (w >= 960) return 3;
    if (w >= 640) return 2;
    return 1;
  }

  static double scaleText(BuildContext context, double base) {
    final w = width(context);
    if (w < 350) return base * 0.9;
    return base;
  }
}

class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({
    super.key,
    required this.child,
    this.maxWidth,
    this.padding,
  });

  final Widget child;
  final double? maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final effectiveMaxWidth = maxWidth ?? Responsive.maxContentWidth(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: effectiveMaxWidth),
        child: padding != null ? Padding(padding: padding!, child: child) : child,
      ),
    );
  }
}
