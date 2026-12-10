import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tour_tokens.dart';
import '../../../core/widgets/phone_viewport_shell.dart';
import '../data/explore_models.dart';
import '../widgets/emotional_avatar.dart';
import '../widgets/walkthrough_chrome.dart';

/// Screen 022 — Share a Helpful Approach, styled after the Screen 022 reference
/// with clean top-right heart icon and bottom-right like count.
class Screen022Contribute extends ConsumerStatefulWidget {
  const Screen022Contribute({super.key, required this.problemId});

  final String problemId;

  @override
  ConsumerState<Screen022Contribute> createState() =>
      _Screen022ContributeState();
}

class _Screen022ContributeState extends ConsumerState<Screen022Contribute> {
  final TextEditingController _recommendController = TextEditingController();
  final TextEditingController _whenBestController = TextEditingController();
  bool _submitted = false;
  bool _showEmptyError = false;

  static const Color _bgTop = Color(0xFFF6F8FC);
  static const Color _bgBottom = Color(0xFFEDF2FA);

  @override
  void dispose() {
    _recommendController.dispose();
    _whenBestController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (_recommendController.text.trim().isEmpty) {
      setState(() => _showEmptyError = true);
      return;
    }
    setState(() {
      _showEmptyError = false;
      _submitted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final problem = ProblemCatalog.findById(widget.problemId);
    final progress = ref.watch(problemProgressMapProvider)[problem.id];
    final likedIds = ref.watch(likedProblemIdsProvider);
    final isLiked = likedIds.contains(problem.id);
    final likeCount = problem.baseLikes + (isLiked ? 1 : 0);
    final useMale = ref.watch(userIsMaleAvatarProvider);

    final completedDots = (progress?.highestDotCompleted ?? 0).clamp(
      0,
      problem.totalDots,
    );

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
                  WalkthroughTopBar(
                    onBack: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/onboarding/screen-011/${problem.id}');
                      }
                    },
                    totalDots: problem.totalDots,
                    completedDots: completedDots > 0 ? completedDots : 5,
                    isLiked: isLiked,
                    likeCount: likeCount,
                    showLikeCounter: true,
                    onToggleLike: null,
                  ),
                  const SizedBox(height: 12),

                  const Text(
                    'Share a Helpful Approach',
                    style: TextStyle(
                      fontFamily: TourTypography.sansFamily,
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: AppColors.nearBlackText,
                    ),
                  ),
                  const SizedBox(height: 14),

                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE1EDFD),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              children: [
                                EmotionalAvatar(
                                  emotion: _submitted
                                      ? AvatarEmotion.happy
                                      : AvatarEmotion.neutral,
                                  useMale: useMale,
                                  size: 56,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFD0D9E8),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: const Text(
                                          'CHALLENGE',
                                          style: TextStyle(
                                            fontFamily:
                                                TourTypography.sansFamily,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.9,
                                            color: AppColors.darkGreyText,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        problem.statement,
                                        style: const TextStyle(
                                          fontFamily: TourTypography.sansFamily,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          height: 1.32,
                                          color: AppColors.nearBlackText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),

                          const Text(
                            'What would you recommend?',
                            style: TextStyle(
                              fontFamily: TourTypography.sansFamily,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.nearBlackText,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _recommendController,
                            maxLines: 4,
                            onChanged: (_) {
                              if (_submitted || _showEmptyError) {
                                setState(() {
                                  _submitted = false;
                                  _showEmptyError = false;
                                });
                              }
                            },
                            decoration: InputDecoration(
                              hintText:
                                  'Describe your approach, exercise, or tip here...',
                              hintStyle: const TextStyle(
                                fontFamily: TourTypography.sansFamily,
                                fontSize: 14,
                                color: Color(0xFF7B879B),
                              ),
                              filled: true,
                              fillColor: AppColors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: _showEmptyError
                                      ? AppColors.coralRed
                                      : const Color(0xFFBFC8D8),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: _showEmptyError
                                      ? AppColors.coralRed
                                      : const Color(0xFFBFC8D8),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(
                                  color: AppColors.darkBlue,
                                  width: 1.6,
                                ),
                              ),
                            ),
                          ),
                          if (_showEmptyError)
                            const Padding(
                              padding: EdgeInsets.only(top: 6),
                              child: Text(
                                'Please share a brief approach before submitting.',
                                style: TextStyle(
                                  fontFamily: TourTypography.sansFamily,
                                  fontSize: 12,
                                  color: AppColors.coralRed,
                                ),
                              ),
                            ),
                          const SizedBox(height: 16),

                          const Text(
                            'When does this approach work best?\n(Optional)',
                            style: TextStyle(
                              fontFamily: TourTypography.sansFamily,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              height: 1.3,
                              color: AppColors.nearBlackText,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _whenBestController,
                            decoration: InputDecoration(
                              hintText:
                                  'e.g., in the morning, during stressful times...',
                              hintStyle: const TextStyle(
                                fontFamily: TourTypography.sansFamily,
                                fontSize: 14,
                                color: Color(0xFF7B879B),
                              ),
                              filled: true,
                              fillColor: AppColors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 13,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: const BorderSide(
                                  color: Color(0xFFBFC8D8),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: const BorderSide(
                                  color: Color(0xFFBFC8D8),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: const BorderSide(
                                  color: AppColors.darkBlue,
                                  width: 1.6,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Icon(
                                  Icons.info_outline_rounded,
                                  size: 17,
                                  color: AppColors.darkGreyText,
                                ),
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Recommendations are reviewed before they appear in the app.',
                                  style: TextStyle(
                                    fontFamily: TourTypography.sansFamily,
                                    fontSize: 12.5,
                                    height: 1.35,
                                    color: AppColors.darkGreyText,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          if (_submitted) ...[
                            const SizedBox(height: 14),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE6F0FD),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.lightBlue,
                                ),
                              ),
                              child: const Text(
                                'Thank you! Your helpful approach has been saved for review.',
                                style: TextStyle(
                                  fontFamily: TourTypography.sansFamily,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkBlue,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.darkBlue,
                        foregroundColor: AppColors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                      onPressed: _handleSubmit,
                      child: const Text(
                        'Submit',
                        style: TextStyle(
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
