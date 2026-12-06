import 'package:material_ui/material_ui.dart';

/// Visual tokens for Screens 002–006 (Quick Tour & Ready destination).
abstract final class TourColors {
  static const Color heroNavy = Color(0xFF1F3A8A);
  static const Color heroNavyDark = Color(0xFF162C6B);
  static const Color coral = Color(0xFFF26B5B);
  static const Color offWhite = Color(0xFFF4F5F9);
  static const Color white = Color(0xFFFFFFFF);
  static const Color slate = Color(0xFF6B7280);
  static const Color inkNavy = Color(0xFF15213F);
  static const Color chipBackground = Color(0xFFEAEFF8);
  static const Color grabHandle = Color(0xFFD6DAE3);
  static const Color borderLight = Color(0xFFE5E7EB);

  // Decision Helper & Focus rings accents
  static const Color bubbleGreen = Color(0xFF8BE2A5);
  static const Color bubbleGreenDeep = Color(0xFF2FA861);
  static const Color bubblePink = Color(0xFFF49AC1);
  static const Color bubbleBlue = Color(0xFF7BB3F5);
  static const Color bubbleGrey = Color(0xFFD8DEE8);
  static const Color sparkleGold = Color(0xFFF6C445);
}

abstract final class TourTypography {
  static const String sansFamily = 'Poppins';
  static const String handwrittenFamily = 'Caveat';

  static const TextStyle eyebrowChip = TextStyle(
    fontFamily: sansFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.5,
    height: 1.2,
    color: TourColors.slate,
  );

  static const TextStyle title = TextStyle(
    fontFamily: sansFamily,
    fontSize: 23,
    fontWeight: FontWeight.w700,
    height: 1.18,
    letterSpacing: -0.3,
    color: TourColors.inkNavy,
  );

  static const TextStyle body = TextStyle(
    fontFamily: sansFamily,
    fontSize: 15.5,
    fontWeight: FontWeight.w400,
    height: 1.44,
    color: TourColors.slate,
  );

  static const TextStyle handwritten = TextStyle(
    fontFamily: handwrittenFamily,
    fontSize: 19,
    fontWeight: FontWeight.w600,
    height: 1.15,
    color: TourColors.inkNavy,
  );
}
