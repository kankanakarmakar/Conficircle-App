import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tour_tokens.dart';
import '../../../core/widgets/phone_viewport_shell.dart';
import '../../onboarding/intake/data/intake_state.dart';
import '../audio/explore_audio_service.dart';
import '../data/explore_models.dart';
import '../widgets/problem_illustration.dart';

/// Screen 011 — Problem Introduction.
///
/// Shows the matching tile illustration and full Level 4 problem statement,
/// a short takeaway, estimated duration badge, synced Like button, discreet
/// contribution link to Screen 022, 6 or 7 progress dots reflecting current or
/// completed walkthrough state, Back (returns to Screen 010 at same scroll
/// position), and Next (starts Screen 012/013, resumes, or finishes to Screen 010).
class Screen011ProblemIntro extends ConsumerStatefulWidget {
  const Screen011ProblemIntro({super.key, required this.problemId});

  final String problemId;

  @override
  ConsumerState<Screen011ProblemIntro> createState() =>
      _Screen011ProblemIntroState();
}

class _Screen011ProblemIntroState extends ConsumerState<Screen011ProblemIntro> {
  bool _nextPressed = false;

  static const Color _bgTop = Color(0xFFF1F5FB);
  static const Color _bgBottom = Color(0xFFE5ECF7);
  static const Color _brandBlue = Color(0xFF214296);

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/onboarding/screen-010');
    }
  }

  void _handleNext(Level4Problem problem, ProblemProgress? progress) {
    final isMuted = ref.read(intakeMutedProvider);
    final audio = ref.read(exploreAudioProvider)..setMuted(isMuted);
    audio.playForwardTone();

    final completedDots = progress?.highestDotCompleted ?? 0;
    final totalDots = problem.totalDots;

    // After finishing Screen 021, all dots are complete -> Next returns to Screen 010,
    // triggers completion sound + haptic + greyed tile.
    if (completedDots >= totalDots) {
      ref.read(pendingTileCompletionIdProvider.notifier).setPending(problem.id);
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/onboarding/screen-010');
      }
      return;
    }

    // Resume last walkthrough screen if mid-attempt; otherwise open Screen 012
    // when configured or Screen 013 otherwise.
    final targetStep = progress?.lastScreenNumber ?? problem.stepNumbers.first;
    context.push('/onboarding/walkthrough/${problem.id}/$targetStep');
  }

  @override
  Widget build(BuildContext context) {
    final problem = ProblemCatalog.findById(widget.problemId);
    final progress = ref.watch(problemProgressMapProvider)[problem.id];
    final likedIds = ref.watch(likedProblemIdsProvider);
    final isLiked = likedIds.contains(problem.id);
    final likeCount = problem.baseLikes + (isLiked ? 1 : 0);

    final completedDots = (progress?.highestDotCompleted ?? 0).clamp(
      0,
      problem.totalDots,
    );
    final allDotsComplete = completedDots >= problem.totalDots;

    return PhoneViewportShell(
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_bgTop, _bgBottom],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top bar: Back + Progress dots + synced Like toggle
                  Row(
                    children: [
                      Semantics(
                        button: true,
                        label: 'Back',
                        child: InkWell(
                          onTap: _handleBack,
                          borderRadius: BorderRadius.circular(20),
                          child: const SizedBox(
                            width: 40,
                            height: 40,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Icon(
                                Icons.arrow_back_rounded,
                                size: 24,
                                color: _brandBlue,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      _WalkthroughDots(
                        totalDots: problem.totalDots,
                        completedDots: completedDots,
                      ),
                      const Spacer(),
                      Semantics(
                        button: true,
                        selected: isLiked,
                        label: isLiked ? 'Unlike problem' : 'Like problem',
                        child: InkWell(
                          onTap: () => ref
                              .read(likedProblemIdsProvider.notifier)
                              .toggle(problem.id),
                          borderRadius: BorderRadius.circular(999),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isLiked
                                  ? TourColors.coral.withValues(alpha: 0.12)
                                  : TourColors.white,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: isLiked
                                    ? TourColors.coral
                                    : const Color(0xFFD7E0F0),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isLiked
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 16,
                                  color: isLiked
                                      ? TourColors.coral
                                      : const Color(0xFF566B92),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  '$likeCount',
                                  style: TextStyle(
                                    fontFamily: TourTypography.sansFamily,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: isLiked
                                        ? TourColors.coral
                                        : const Color(0xFF283B63),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Scrollable intro card content
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Hero illustration container matching Screen 010 tile
                          Container(
                            height: 228,
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: TourColors.white,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: const Color(0xFFE0E8F5),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF142447)
                                      .withValues(alpha: 0.06),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE8EFFA),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        problem.category,
                                        style: const TextStyle(
                                          fontFamily: TourTypography.sansFamily,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: _brandBlue,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF4F7FC),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.schedule_rounded,
                                            size: 13,
                                            color: Color(0xFF4D6084),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            problem.durationLabel,
                                            style: const TextStyle(
                                              fontFamily:
                                                  TourTypography.sansFamily,
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF4D6084),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Expanded(
                                  child: ProblemIllustration(
                                    style: problem.artStyle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),

                          Text(
                            problem.statement,
                            style: const TextStyle(
                              fontFamily: TourTypography.sansFamily,
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                              height: 1.24,
                              letterSpacing: -0.3,
                              color: Color(0xFF142447),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Takeaway card
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: TourColors.white.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFDCE5F4),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'KEY TAKEAWAY',
                                  style: TextStyle(
                                    fontFamily: TourTypography.sansFamily,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.2,
                                    color: _brandBlue,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  problem.takeaway,
                                  style: const TextStyle(
                                    fontFamily: TourTypography.sansFamily,
                                    fontSize: 14,
                                    height: 1.4,
                                    color: Color(0xFF394D73),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Discreet contribution link to Screen 022
                          Center(
                            child: TextButton(
                              onPressed: () => context.push(
                                '/onboarding/screen-022/${problem.id}',
                              ),
                              child: const Text(
                                'Have a helpful approach to share?',
                                style: TextStyle(
                                  fontFamily: TourTypography.sansFamily,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  decoration: TextDecoration.underline,
                                  color: Color(0xFF4D6084),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Bottom Next button with immediate press scale feedback
                  Semantics(
                    button: true,
                    label: 'Next',
                    child: AnimatedScale(
                      scale: _nextPressed ? 0.96 : 1.0,
                      duration: const Duration(milliseconds: 90),
                      child: Listener(
                        onPointerDown: (_) =>
                            setState(() => _nextPressed = true),
                        onPointerUp: (_) =>
                            setState(() => _nextPressed = false),
                        onPointerCancel: (_) =>
                            setState(() => _nextPressed = false),
                        child: SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: TourColors.heroNavy,
                              foregroundColor: TourColors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(27),
                              ),
                            ),
                            onPressed: () => _handleNext(problem, progress),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  allDotsComplete
                                      ? 'Finish & Return'
                                      : (completedDots > 0
                                            ? 'Continue'
                                            : 'Next'),
                                  style: const TextStyle(
                                    fontFamily: TourTypography.sansFamily,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 19,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WalkthroughDots extends StatelessWidget {
  const _WalkthroughDots({
    required this.totalDots,
    required this.completedDots,
  });

  final int totalDots;
  final int completedDots;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(totalDots, (i) {
        final filled = i < completedDots;
        return Padding(
          padding: const EdgeInsets.only(right: 5),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: filled ? 11 : 9,
            height: filled ? 11 : 9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: filled ? const Color(0xFF214296) : Colors.transparent,
              border: Border.all(
                color: filled
                    ? const Color(0xFF214296)
                    : const Color(0xFF9AA8C0),
                width: 1.6,
              ),
            ),
          ),
        );
      }),
    );
  }
}
