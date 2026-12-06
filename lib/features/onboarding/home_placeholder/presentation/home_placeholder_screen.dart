import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/tour_tokens.dart';
import '../../../explore/data/explore_models.dart';
import '../../intake/data/intake_state.dart';

/// Simple Home placeholder screen reached after completing onboarding.
class HomePlaceholderScreen extends ConsumerWidget {
  const HomePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: TourColors.offWhite,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Home placeholder', style: TourTypography.title),
                const SizedBox(height: 16),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: TourColors.heroNavy,
                    side: const BorderSide(color: TourColors.borderLight),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                  onPressed: () {
                    ref.read(selectedReasonsProvider.notifier).clear();
                    ref.read(selectedInterestsProvider.notifier).clear();
                    ref.read(isLoggedInProvider.notifier).logOut();
                    ref.read(exploreScrollOffsetProvider.notifier).save(0.0);
                    context.go('/onboarding/screen-001');
                  },
                  child: const Text('Replay Onboarding'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
