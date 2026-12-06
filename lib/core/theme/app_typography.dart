import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Typography styles for ConfiCircle using locally bundled fonts.
abstract final class AppTypography {
  static const String playfairFamily = 'PlayfairDisplay';
  static const String poppinsFamily = 'Poppins';
  static const String montserratFamily = 'Montserrat';
  static const String nexaFamily = 'Nexa';
  static const String caveatFamily = 'Caveat';

  static const TextStyle displayHeadline = TextStyle(
    fontFamily: playfairFamily,
    fontSize: 41,
    fontWeight: FontWeight.w700,
    height: 1.08,
    letterSpacing: -0.4,
    color: AppColors.nearBlackText,
  );

  static const TextStyle bodyRegular = TextStyle(
    fontFamily: poppinsFamily,
    fontSize: 16.5,
    fontWeight: FontWeight.w400,
    height: 1.42,
    color: AppColors.darkGreyText,
  );

  static const TextStyle handwritten = TextStyle(
    fontFamily: caveatFamily,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.2,
    color: AppColors.nearBlackText,
  );

  static const TextStyle buttonLabel = TextStyle(
    fontFamily: poppinsFamily,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    height: 1.2,
    letterSpacing: 0.1,
    color: AppColors.white,
  );
}
