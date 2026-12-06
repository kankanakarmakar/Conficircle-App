import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Top hero panel using strictly ConfiCircle brand colours (`#4475D7`, `#173883`,
/// `#15213F`) with a Light Blue (`#4475D7`) center glow so the transparent
/// Dark Blue (`#173883`) + Coral-Red (`#F2432C`) logo remains clearly legible
/// without any white background disc.
class HeroPanel extends StatelessWidget {
  const HeroPanel({
    super.key,
    required this.height,
    required this.bottomCornerRadius,
    required this.child,
  });

  final double height;
  final double bottomCornerRadius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(
        bottom: Radius.circular(bottomCornerRadius),
      ),
      child: Container(
        width: double.infinity,
        height: height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.lightBlue,
              AppColors.darkBlue,
              AppColors.nearBlackText,
            ],
            stops: [0.0, 0.72, 1.0],
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0.0, 0.0),
              radius: 0.72,
              colors: [
                AppColors.greyBgPrimary.withValues(alpha: 0.24),
                AppColors.lightBlue.withValues(alpha: 0.30),
                AppColors.darkBlue.withValues(alpha: 0.0),
              ],
              stops: const [0.0, 0.45, 1.0],
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
