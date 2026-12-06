import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tour_tokens.dart';
import '../../../core/widgets/phone_viewport_shell.dart';
import '../../onboarding/intake/data/intake_state.dart';
import '../audio/explore_audio_service.dart';
import '../data/explore_models.dart';

/// Interactive step screens (`Screen012`..`Screen021`) for the selected Level 4
/// problem. Tracks progress dots accurately and returns to Screen 011 when
/// Screen 021 finishes.
class WalkthroughStepScreen extends ConsumerStatefulWidget {
  const WalkthroughStepScreen({
    super.key,
    required this.problemId,
    required this.stepNumber,
  });

  final String problemId;
  final int stepNumber;

  @override
  ConsumerState<WalkthroughStepScreen> createState() =>
      _WalkthroughStepScreenState();
}

class _WalkthroughStepScreenState extends ConsumerState<WalkthroughStepScreen> {
  final TextEditingController _noteController = TextEditingController();

  static const Color _bgTop = Color(0xFFF1F5FB);
  static const Color _bgBottom = Color(0xFFE5ECF7);
  static const Color _brandBlue = Color(0xFF214296);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _recordVisit();
    });
  }

  void _recordVisit() {
    if (!mounted) return;
    final problem = ProblemCatalog.findById(widget.problemId);
    final steps = problem.stepNumbers;
    final idx = steps.indexOf(widget.stepNumber);
    if (idx >= 0) {
      ref
          .read(problemProgressMapProvider.notifier)
          .recordStepVisited(
            problemId: problem.id,
            dotIndexCompleted: idx + 1,
            screenNumber: widget.stepNumber,
          );
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  String _stepPrompt(int screenNum, Level4Problem problem) {
    return switch (screenNum) {
      12 =>
        'Before diving in, rate how challenging "${problem.category}" feels for you today and spot what feels easiest to adjust.',
      13 => 'Name one recent real situation where this problem showed up so we can anchor your next practical step.',
      15 => 'Reframe the moment: what is one helpful signal or perspective you can carry into the next conversation?',
      17 => 'Choose one small 5-minute action you are willing to try within the next 48 hours.',
      19 => 'Spot one potential obstacle ahead and write a quick if-then fallback plan.',
      20 => 'Review your quick takeaway: "${problem.takeaway}"',
      _ => 'Final check-in (Screen021): Confirm your commitment and complete this walkthrough.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final problem = ProblemCatalog.findById(widget.problemId);
    final steps = problem.stepNumbers;
    final idx = steps.indexOf(widget.stepNumber).clamp(0, steps.length - 1);
    final isFinal = idx == steps.length - 1;

    final likedIds = ref.watch(likedProblemIdsProvider);
    final isLiked = likedIds.contains(problem.id);
    final likeCount = problem.baseLikes + (isLiked ? 1 : 0);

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
                  // Top bar: Back + Dots + Synced Like button
                  Row(
                    children: [
                      Semantics(
                        button: true,
                        label: 'Back to Problem Introduction',
                        child: InkWell(
                          onTap: () => context.go(
                            '/onboarding/screen-011/${problem.id}',
                          ),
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
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(steps.length, (i) {
                          final active = i <= idx;
                          return Padding(
                            padding: const EdgeInsets.only(right: 5),
                            child: Container(
                              width: active ? 11 : 9,
                              height: active ? 11 : 9,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: active ? _brandBlue : Colors.transparent,
                                border: Border.all(
                                  color: active
                                      ? _brandBlue
                                      : const Color(0xFF9AA8C0),
                                  width: 1.6,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () => ref
                            .read(likedProblemIdsProvider.notifier)
                            .toggle(problem.id),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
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
                    ],
                  ),
                  const SizedBox(height: 16),

                  Text(
                    'SCREEN 0${widget.stepNumber} · STEP ${idx + 1} OF ${steps.length}',
                    style: const TextStyle(
                      fontFamily: TourTypography.sansFamily,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: _brandBlue,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    problem.statement,
                    style: const TextStyle(
                      fontFamily: TourTypography.sansFamily,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      height: 1.24,
                      color: Color(0xFF142447),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: TourColors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE0E8F5)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _stepPrompt(widget.stepNumber, problem),
                            style: const TextStyle(
                              fontFamily: TourTypography.sansFamily,
                              fontSize: 15,
                              height: 1.45,
                              color: Color(0xFF26385B),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _noteController,
                            maxLines: 3,
                            decoration: InputDecoration(
                              hintText: 'Optional reflection note...',
                              hintStyle: const TextStyle(
                                fontFamily: TourTypography.sansFamily,
                                fontSize: 13.5,
                                color: Color(0xFF8C99B0),
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF6F9FF),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: Color(0xFFDCE5F4),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: Color(0xFFDCE5F4),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  SizedBox(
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
                      onPressed: () {
                        final isMuted = ref.read(intakeMutedProvider);
                        final audio = ref.read(exploreAudioProvider)
                          ..setMuted(isMuted);
                        audio.playForwardTone();

                        if (isFinal) {
                          ref
                              .read(problemProgressMapProvider.notifier)
                              .markCompleted(
                                problemId: problem.id,
                                totalDots: problem.totalDots,
                              );
                          context.go('/onboarding/screen-011/${problem.id}');
                        } else {
                          final nextStep = steps[idx + 1];
                          context.go(
                            '/onboarding/walkthrough/${problem.id}/$nextStep',
                          );
                        }
                      },
                      child: Text(
                        isFinal ? 'Complete Screen021' : 'Continue',
                        style: const TextStyle(
                          fontFamily: TourTypography.sansFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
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
