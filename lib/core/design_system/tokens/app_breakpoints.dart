class AppBreakpoints {
  AppBreakpoints._();

  static const double compact = 600;
  static const double medium = 840;
  static const double expanded = 1200;

  static bool isTablet(double width) => width >= compact;

  static int productColumns(double width) {
    if (width >= expanded) return 4;
    if (width >= medium) return 3;
    if (width >= compact) return 3;
    return 2;
  }

  static double pagePadding(double width) {
    if (width >= expanded) return 48;
    if (width >= compact) return 28;
    return 20;
  }

  static double contentMaxWidth(double width) {
    if (width >= expanded) return 1120;
    return width;
  }
}
