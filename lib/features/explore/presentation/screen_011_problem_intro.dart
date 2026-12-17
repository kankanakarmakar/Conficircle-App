import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tour_tokens.dart';
import '../../../core/widgets/phone_viewport_shell.dart';
import '../../onboarding/intake/data/intake_state.dart';
import '../audio/explore_audio_service.dart';
import '../data/explore_models.dart';
import '../widgets/problem_illustration.dart';
import '../widgets/walkthrough_chrome.dart';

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
    final session =
        ref.watch(walkthroughSessionMapProvider)[problem.id] ??
        const WalkthroughSessionState();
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
                  // Top bar: Back + Progress dots + read-only popping Like counter
                  WalkthroughTopBar(
                    onBack: _handleBack,
                    totalDots: problem.totalDots,
                    completedDots: completedDots,
                    activeDotIndex:
                        (completedDots == 0 &&
                                progress?.lastScreenNumber == null) ||
                            allDotsComplete
                        ? null
                        : completedDots,
                    isLiked: isLiked,
                    likeCount: likeCount,
                    showLikeCounter: true,
                    onToggleLike: null,
                  ),
                  const SizedBox(height: 12),

                  // Scrollable intro card content
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (session.savedConfirmationMessage != null) ...[
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 11,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE3F4EC),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: const Color(0xFF9AD5B7),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    size: 19,
                                    color: Color(0xFF1B7A4B),
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Text(
                                      session.savedConfirmationMessage!,
                                      style: const TextStyle(
                                        fontFamily: TourTypography.sansFamily,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF144D31),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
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
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            problem.topicIcon,
                                            size: 13.5,
                                            color: _brandBlue,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            problem.category,
                                            style: const TextStyle(
                                              fontFamily:
                                                  TourTypography.sansFamily,
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w600,
                                              color: _brandBlue,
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

                          if (problem.problemTitle != null &&
                              problem.problemTitle!.isNotEmpty) ...[
                            Text(
                              problem.problemTitle!,
                              style: const TextStyle(
                                fontFamily: TourTypography.sansFamily,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                                color: _brandBlue,
                              ),
                            ),
                            const SizedBox(height: 5),
                          ],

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
                          if (problem.introduction != null &&
                              problem.introduction!.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              problem.introduction!,
                              style: const TextStyle(
                                fontFamily: TourTypography.sansFamily,
                                fontSize: 14,
                                height: 1.42,
                                color: Color(0xFF394D73),
                              ),
                            ),
                          ],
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

                  // Bottom action row: dedicated Like button on exact left, separated from Next/Continue
                  Row(
                    children: [
                      InteractiveLikeButton(
                        isLiked: isLiked,
                        onTap: () {
                          final isMuted = ref.read(intakeMutedProvider);
                          (ref.read(
                            exploreAudioProvider,
                          )..setMuted(isMuted)).playSelectTick();
                          HapticFeedback.lightImpact();
                          ref
                              .read(likedProblemIdsProvider.notifier)
                              .toggle(problem.id);
                        },
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Semantics(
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
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(27),
                                    ),
                                  ),
                                  onPressed: () =>
                                      _handleNext(problem, progress),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          allDotsComplete
                                              ? 'Finish & Return'
                                              : (completedDots > 0
                                                    ? 'Continue'
                                                    : 'Next'),
                                          style: const TextStyle(
                                            fontFamily:
                                                TourTypography.sansFamily,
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
                        ),
                      ),
                    ],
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
