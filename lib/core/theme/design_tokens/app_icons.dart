/// Icon size tokens for Aureus.
///
/// Glyphs currently come from Flutter's built-in Material icon set;
/// these size tokens let us swap to a Lucide-based icon pack later
/// without touching call sites.
final class AppIconSize {
  AppIconSize._();

  static const double small = 16;
  static const double medium = 20;
  static const double large = 24;
  static const double extraLarge = 32;
}