import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/assets.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/theme/app_colors.dart';

/// Renders the two circular portraits tucked behind the compass ring on the
/// left and right screen edges. Uses original avatar art untouched.
class AvatarPair extends StatelessWidget {
  const AvatarPair({
    super.key,
    required this.screenWidth,
    required this.compassCenterY,
    required this.progress,
  });

  final double screenWidth;
  final double compassCenterY;
  final double progress;

  @override
  Widget build(BuildContext context) {
    if (progress <= 0.005) return const SizedBox.shrink();

    final diameter = screenWidth * AppDimensions.avatarDiameterWidthRatio;
    final finalEdgeOffset = -diameter * AppDimensions.avatarEdgeClipRatio;
    final offscreenOffset = -diameter * 1.15;
    final currentEdgeOffset =
        offscreenOffset + (finalEdgeOffset - offscreenOffset) * progress;
    final opacity = progress.clamp(0.0, 1.0);
    final top = compassCenterY - diameter * 0.5;

    return RepaintBoundary(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: currentEdgeOffset,
            top: top,
            child: Opacity(
              opacity: opacity,
              child: _AvatarCircle(
                diameter: diameter,
                assetPath: AppAssets.avatarFemale,
              ),
            ),
          ),
          Positioned(
            right: currentEdgeOffset,
            top: top,
            child: Opacity(
              opacity: opacity,
              child: _AvatarCircle(
                diameter: diameter,
                assetPath: AppAssets.avatarMale,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarCircle extends StatelessWidget {
  const _AvatarCircle({required this.diameter, required this.assetPath});

  final double diameter;
  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.avatarBackground,
        border: Border.all(
          color: AppColors.avatarBorder.withValues(alpha: 0.78),
          width: 1.6,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.navyDeep.withValues(alpha: 0.28),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          assetPath,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          cacheWidth: 256,
          filterQuality: FilterQuality.low,
        ),
      ),
    );
  }
}
