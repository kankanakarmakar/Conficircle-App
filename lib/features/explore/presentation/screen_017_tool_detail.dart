import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tour_tokens.dart';
import '../../../core/widgets/phone_viewport_shell.dart';
import '../data/explore_models.dart';
import '../data/walkthrough_content.dart';
import '../widgets/common_media_handler.dart';
import '../widgets/walkthrough_chrome.dart';

/// Screen 017 — Interactive Practical Tool sub-screen opened from Screen 016.
///
/// Displays the selected tool's title, description, available resource content,
/// instructions and expected outcome, plus associated media & file/link
/// controls using the common [CommonMediaHandler]. Omits progress dots, keeps
/// Back & Like visible, stops media/audio on leave, and returns to Screen 016
/// at the exact scroll position.
class Screen017ToolDetail extends ConsumerStatefulWidget {
  const Screen017ToolDetail({
    super.key,
    required this.problemId,
    required this.toolId,
  });

  final String problemId;
  final String toolId;

  @override
  ConsumerState<Screen017ToolDetail> createState() =>
      _Screen017ToolDetailState();
}

class _Screen017ToolDetailState extends ConsumerState<Screen017ToolDetail> {
  final Set<int> _checkedSteps = <int>{};
  late final TextEditingController _practiceController;
  final MediaHandlerController _mediaController = MediaHandlerController();
  bool _prefilled = false;

  static const Color _bgTop = Color(0xFFF1F6FC);
  static const Color _bgBottom = Color(0xFFE7EFFA);

  @override
  void initState() {
    super.initState();
    _practiceController = TextEditingController();
  }

  @override
  void dispose() {
    _mediaController.stopPlaybackAndAudio();
    _practiceController.dispose();
    super.dispose();
  }

  void _goBack() {
    _mediaController.stopPlaybackAndAudio();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/onboarding/walkthrough/${widget.problemId}/16');
    }
  }

  @override
  Widget build(BuildContext context) {
    final problem = ProblemCatalog.findById(widget.problemId);
    final session =
        ref.watch(walkthroughSessionMapProvider)[problem.id] ??
        const WalkthroughSessionState();
    final tool = WalkthroughContentCatalog.findTool(
      problem,
      session.selectedGoalId,
      widget.toolId,
    );

    if (!_prefilled) {
      _prefilled = true;
      _practiceController.text = tool.templateExample;
    }

    final likedIds = ref.watch(likedProblemIdsProvider);
    final isLiked = likedIds.contains(problem.id);
    final likeCount = problem.baseLikes + (isLiked ? 1 : 0);

    return PopScope(
      onPopInvokedWithResult: (_, _) => _mediaController.stopPlaybackAndAudio(),
      child: PhoneViewportShell(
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
                  // Progress dots explicitly omitted (`totalDots: 0`); Like stays visible.
                  WalkthroughTopBar(
                    backLabel: 'Back to Practical Tools & You May Like',
                    onBack: _goBack,
                    totalDots: 0,
                    isLiked: isLiked,
                    likeCount: likeCount,
                    showLikeCounter: true,
                    onToggleLike: () => ref
                        .read(likedProblemIdsProvider.notifier)
                        .toggle(problem.id),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE1EDFD),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(tool.icon, size: 14, color: AppColors.darkBlue),
                        const SizedBox(width: 5),
                        const Text(
                          'PRACTICAL TOOL',
                          style: TextStyle(
                            fontFamily: TourTypography.sansFamily,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.9,
                            color: AppColors.darkBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  Text(
                    tool.title,
                    style: const TextStyle(
                      fontFamily: TourTypography.sansFamily,
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      height: 1.18,
                      letterSpacing: -0.4,
                      color: AppColors.nearBlackText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tool.helpsWith,
                    style: const TextStyle(
                      fontFamily: TourTypography.sansFamily,
                      fontSize: 14,
                      height: 1.4,
                      color: AppColors.darkGreyText,
                    ),
                  ),
                  const SizedBox(height: 16),

                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (tool.mediaType != ResourceMediaType.none ||
                                (tool.fileUrl != null &&
                                    tool.fileUrl!.isNotEmpty)) ...[
                              CommonMediaHandler(
                                mediaType: tool.mediaType,
                                title: tool.title,
                                accentColor: tool.mediaAccentColor,
                                durationSeconds: tool.mediaDurationSeconds,
                                captionCues: tool.mediaCaptionCues,
                                thumbnailOverlay: tool.thumbnailLabel,
                                fileUrl: tool.fileUrl,
                                fileLabel: tool.fileLabel,
                                controller: _mediaController,
                              ),
                              const SizedBox(height: 14),
                            ],

                            if (tool.content != null &&
                                tool.content!.trim().isNotEmpty) ...[
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: const Color(0xFFDCE5F4),
                                  ),
                                ),
                                child: Text(
                                  tool.content!,
                                  style: const TextStyle(
                                    fontFamily: TourTypography.sansFamily,
                                    fontSize: 13.6,
                                    height: 1.4,
                                    color: AppColors.nearBlackText,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],

                            const Text(
                              'Instructions — Quick steps to try right now',
                              style: TextStyle(
                                fontFamily: TourTypography.sansFamily,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.nearBlackText,
                              ),
                            ),
                          const SizedBox(height: 10),
                          for (var i = 0; i < tool.steps.length; i++) ...[
                            InkWell(
                              onTap: () {
                                setState(() {
                                  if (!_checkedSteps.remove(i)) {
                                    _checkedSteps.add(i);
                                  }
                                });
                              },
                              borderRadius: BorderRadius.circular(14),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: _checkedSteps.contains(i)
                                      ? const Color(0xFFE3F1FC)
                                      : AppColors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: _checkedSteps.contains(i)
                                        ? AppColors.darkBlue
                                        : const Color(0xFFDCE5F4),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 22,
                                      height: 22,
                                      margin: const EdgeInsets.only(top: 1),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: _checkedSteps.contains(i)
                                            ? AppColors.darkBlue
                                            : const Color(0xFFE8EFFA),
                                      ),
                                      child: _checkedSteps.contains(i)
                                          ? const Icon(
                                              Icons.check_rounded,
                                              size: 14,
                                              color: AppColors.white,
                                            )
                                          : Center(
                                              child: Text(
                                                '${i + 1}',
                                                style: const TextStyle(
                                                  fontFamily:
                                                      TourTypography.sansFamily,
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.darkBlue,
                                                ),
                                              ),
                                            ),
                                    ),
                                    const SizedBox(width: 11),
                                    Expanded(
                                      child: Text(
                                        tool.steps[i],
                                        style: const TextStyle(
                                          fontFamily: TourTypography.sansFamily,
                                          fontSize: 13.8,
                                          height: 1.38,
                                          color: AppColors.nearBlackText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 9),
                          ],
                          const SizedBox(height: 8),

                          if (tool.expectedOutcome != null &&
                              tool.expectedOutcome!.isNotEmpty) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE7F2FB),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.lightBlue.withValues(
                                    alpha: 0.45,
                                  ),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.verified_outlined,
                                        size: 15,
                                        color: AppColors.darkBlue,
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        'EXPECTED OUTCOME',
                                        style: TextStyle(
                                          fontFamily: TourTypography.sansFamily,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.0,
                                          color: AppColors.darkBlue,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    tool.expectedOutcome!,
                                    style: const TextStyle(
                                      fontFamily: TourTypography.sansFamily,
                                      fontSize: 13.4,
                                      height: 1.38,
                                      color: AppColors.nearBlackText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],

                          const Text(
                            'Try drafting your own version',
                            style: TextStyle(
                              fontFamily: TourTypography.sansFamily,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.nearBlackText,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _practiceController,
                            maxLines: 3,
                            decoration: InputDecoration(
                              hintText: tool.practiceHint,
                              hintStyle: const TextStyle(
                                fontFamily: TourTypography.sansFamily,
                                fontSize: 13.5,
                                color: Color(0xFF7B879B),
                              ),
                              filled: true,
                              fillColor: AppColors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: Color(0xFFD0DBEE),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: Color(0xFFD0DBEE),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: AppColors.darkBlue,
                                  width: 1.6,
                                ),
                              ),
                            ),
                          ),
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
                      onPressed: _goBack,
                      child: const Text(
                        'Done · Back to Resources',
                        style: TextStyle(
                          fontFamily: TourTypography.sansFamily,
                          fontSize: 15.5,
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
    ),
    );
  }
}
