class Responsive {
  Responsive._();

  static bool isMobile(double width) {
    return width < 600;
  }

  static bool isTablet(double width) {
    return width >= 600 && width < 1000;
  }

  static bool isDesktop(double width) {
    return width >= 1000;
  }
}