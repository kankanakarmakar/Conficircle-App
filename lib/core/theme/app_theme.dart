import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// Root iOS-first theme for ConfiCircle using strict brand colours & fonts.
abstract final class AppTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.greyBgLight,
      fontFamily: AppTypography.poppinsFamily,
      colorScheme: const ColorScheme.light(
        primary: AppColors.darkBlue,
        secondary: AppColors.lightBlue,
        tertiary: AppColors.coralRed,
        surface: AppColors.greyBgLight,
        onPrimary: AppColors.white,
        onSurface: AppColors.nearBlackText,
      ),
      textTheme: const TextTheme(
        displayMedium: AppTypography.displayHeadline,
        bodyMedium: AppTypography.bodyRegular,
        labelLarge: AppTypography.buttonLabel,
      ),
    );
  }
}
