/// Proportions and layout constants matched to the reference video.
abstract final class AppDimensions {
  /// Hero panel final height ratio (`593 / 1091` in `f_096.png`).
  static const double heroFinalHeightRatio = 0.5435;

  /// Rounded bottom corner radius on the hero panel (`~44 dp`).
  static const double heroBottomCornerRadius = 44.0;

  /// Compass outer ring diameter as a fraction of screen width (`~56%`).
  static const double compassDiameterWidthRatio = 0.56;

  /// Avatar circular frame diameter as a fraction of screen width (`~33.5%`).
  static const double avatarDiameterWidthRatio = 0.335;

  /// Fraction of each avatar clipped off the left/right screen edges.
  static const double avatarEdgeClipRatio = 0.08;

  /// Primary pill CTA dimensions.
  static const double pillButtonWidth = 256.0;
  static const double pillButtonHeight = 58.0;
  static const double pillButtonBorderWidth = 2.6;
}
