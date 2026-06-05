/// Spacing system — 4px base unit.
/// Border radius tokens.
class AppSpacing {
  AppSpacing._();
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16; // default screen margin
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

class AppRadius {
  AppRadius._();
  static const double pill = 999;
  static const double chip = 8;
  static const double card = 12;
  static const double sheet = 16;
  static const double button = 12; // most CTAs are 12; large radius 16/24 used in specific places
}

class AppSizes {
  AppSizes._();
  // Touch targets (WCAG)
  static const double minTouch = 44;
  // Buttons
  static const double btnLarge = 56;
  static const double btnMedium = 48;
  static const double btnSmall = 40;
  // Inputs
  static const double inputHeight = 48;
  // Avatars
  static const double avatar32 = 32;
  static const double avatar40 = 40;
  static const double avatar48 = 48;
  static const double avatar64 = 64;
  static const double avatar80 = 80;
  static const double avatar100 = 100;
}
