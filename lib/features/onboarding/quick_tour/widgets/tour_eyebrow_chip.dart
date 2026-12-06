import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/tour_tokens.dart';

/// Soft rounded pill chip for Quick Tour eyebrows ("QUICK TOUR · 3 OF 4").
class TourEyebrowChip extends StatelessWidget {
  const TourEyebrowChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: TourColors.chipBackground,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(label, style: TourTypography.eyebrowChip),
      ),
    );
  }
}
