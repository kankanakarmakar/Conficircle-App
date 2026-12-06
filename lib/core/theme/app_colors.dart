import 'package:material_ui/material_ui.dart';

/// Strict ConfiCircle brand palette.
///
/// Only the 8 approved ConfiCircle brand colours are used across the UI,
/// animations, and logo:
/// - `#173883` Dark Blue - Primary Brand Colour
/// - `#F2432C` Coral-Red - Primary Brand Colour
/// - `#4475D7` Light Blue
/// - `#E4E4E4` Grey for Background - Primary Brand Colour
/// - `#F9F9F9` Grey for Background
/// - `#FFFFFF` White for Background
/// - `#555555` Dark Grey for Text
/// - `#15213F` Near-Black for Text
abstract final class AppColors {
  // Core 8 brand tokens
  static const Color darkBlue = Color(0xFF173883);
  static const Color coralRed = Color(0xFFF2432C);
  static const Color lightBlue = Color(0xFF4475D7);
  static const Color greyBgPrimary = Color(0xFFE4E4E4);
  static const Color greyBgLight = Color(0xFFF9F9F9);
  static const Color white = Color(0xFFFFFFFF);
  static const Color darkGreyText = Color(0xFF555555);
  static const Color nearBlackText = Color(0xFF15213F);

  // Semantic aliases strictly mapped to the 8 brand tokens (no mixed colours)
  static const Color navyDeep = nearBlackText;
  static const Color brandBlue = darkBlue;
  static const Color accentBlue = lightBlue;
  static const Color grey = darkGreyText;
  static const Color lightBorder = greyBgPrimary;
  static const Color lightSurface = greyBgLight;

  static const Color heroNavyTop = darkBlue;
  static const Color heroNavyMid = darkBlue;
  static const Color heroNavyBottom = nearBlackText;

  static const Color neumorphicBase = darkBlue;
  static const Color neumorphicShadow = nearBlackText;
  static const Color neumorphicHighlight = white;

  static const Color smokeWarmLight = coralRed;
  static const Color smokeWarmMid = coralRed;
  static const Color smokeWarmDeep = coralRed;
  static const Color smokeCoolLight = lightBlue;
  static const Color smokeCoolMid = lightBlue;
  static const Color smokeCoolDeep = darkBlue;

  static const Color compassFaceTop = white;
  static const Color compassFaceBottom = greyBgLight;

  static const Color rippleStroke = greyBgPrimary;
  static const Color coralArcHighlight = coralRed;

  static const Color avatarBackground = greyBgPrimary;
  static const Color avatarBorder = white;

  static const Color eyebrowSteel = darkGreyText;
  static const Color sheetBackground = greyBgLight;
  static const Color buttonFill = nearBlackText;
  static const Color buttonBorderCoral = coralRed;
  static const Color buttonBorderCyan = lightBlue;
}
