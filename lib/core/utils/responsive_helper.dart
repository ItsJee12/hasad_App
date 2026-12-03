import 'package:flutter/material.dart';

/// أداة مساعدة للتجاوب مع مقاسات الجوال والتابلت (العمودي والأفقي).
class ResponsiveHelper {
  ResponsiveHelper._();

  static const double tabletBreakpoint = 600.0;
  static const double desktopBreakpoint = 1024.0;

  static bool isTablet(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= tabletBreakpoint;
  }

  static int gridColumnCount(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= desktopBreakpoint) return 3;
    if (width >= tabletBreakpoint) return 2;
    return 1;
  }

  static double maxContentWidth(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= desktopBreakpoint) return 960;
    if (width >= tabletBreakpoint) return 720;
    return width;
  }
}
