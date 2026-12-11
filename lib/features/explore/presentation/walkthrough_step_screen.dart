import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tour_tokens.dart';
import '../../../core/widgets/phone_viewport_shell.dart';
import '../../onboarding/intake/data/intake_state.dart';
import '../audio/explore_audio_service.dart';
import '../data/explore_models.dart';
import '../data/walkthrough_content.dart';
import '../widgets/answer_reaction_popup.dart';
import '../widgets/emotional_avatar.dart';
import '../widgets/walkthrough_chrome.dart';

/// Interactive walkthrough screens (`Screen012`..`Screen021`) implementing:
/// - `Screen012`: "What do you want?" radio path selector (when configured)
/// - `Screen013`–`Screen015`: Scenario Questions 1–3 of 3 with immediate option
///   highlight, Check Answer reveal, Happy/Sad interactive companion avatars,
///   cheer sound, and retained state when returning to Screen 011
/// - `Screen016`: Build Your Action Plan
/// - `Screen020`: Review Your Action Plan
/// - `Screen021`: Final Check-in & completion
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

class _AnswerPopupData {
  const _AnswerPopupData({
    required this.reactionKey,
    required this.isCorrect,
    required this.headline,
    required this.justification,
    required this.primaryActionLabel,
  });

  final String reactionKey;
  final bool isCorrect;
  final String headline;
  final String justification;
  final String primaryActionLabel;
}

class _WalkthroughStepScreenState extends ConsumerState<WalkthroughStepScreen> {
  final TextEditingController _whatController = TextEditingController();
  final TextEditingController _successController = TextEditingController();
  late ScrollController _toolsScrollController;
  bool _showWhatError = false;
  _AnswerPopupData? _activeReactionPopup;

  static const Color _bgTop = Color(0xFFF1F6FC);
  static const Color _bgBottom = Color(0xFFE7EFFA);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final path in const [
      AppAssets.avatarFemaleHappy,
      AppAssets.avatarFemaleSad,
      AppAssets.avatarMaleHappy,
      AppAssets.avatarMaleSad,
    ]) {
      precacheImage(ResizeImage(AssetImage(path), width: 420), context);
    }
  }

  @override
  void initState() {
    super.initState();
    final savedToolsOffset =
        ref.read(toolsScrollOffsetProvider)[widget.problemId] ?? 0.0;
    _toolsScrollController = ScrollController(
      initialScrollOffset: savedToolsOffset,
    )..addListener(_onToolsScroll);
    _syncControllersFromSession();
    WidgetsBinding.instance.addPostFrameCallback((_) => _recordVisit());
  }

  void _onToolsScroll() {
    if (!_toolsScrollController.hasClients || widget.stepNumber != 16) return;
    ref
        .read(toolsScrollOffsetProvider.notifier)
        .save(widget.problemId, _toolsScrollController.offset);
  }

  @override
  void didUpdateWidget(covariant WalkthroughStepScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stepNumber != widget.stepNumber ||
        oldWidget.problemId != widget.problemId) {
      _showWhatError = false;
      _activeReactionPopup = null;
      if (oldWidget.problemId != widget.problemId) {
        _toolsScrollController
          ..removeListener(_onToolsScroll)
          ..dispose();
        final savedOffset =
            ref.read(toolsScrollOffsetProvider)[widget.problemId] ?? 0.0;
        _toolsScrollController = ScrollController(
          initialScrollOffset: savedOffset,
        )..addListener(_onToolsScroll);
      }
      _syncControllersFromSession();
      WidgetsBinding.instance.addPostFrameCallback((_) => _recordVisit());
    }
  }

  void _syncControllersFromSession() {
    final session =
        ref.read(walkthroughSessionMapProvider)[widget.problemId] ??
        const WalkthroughSessionState();
    if (_whatController.text != session.actionWhat) {
      _whatController.text = session.actionWhat;
    }
    if (_successController.text != session.actionSuccess) {
      _successController.text = session.actionSuccess;
    }
  }

  void _recordVisit() {
    if (!mounted) return;
    final problem = ProblemCatalog.findById(widget.problemId);
    final dotIdx = problem.dotIndexForStep(widget.stepNumber);
    // For Screens 012–016, the active step dot turns completed only when the
    // user confirms/checks/continues; steps 019+ advance progress immediately.
    final completedDots = widget.stepNumber <= 16 ? dotIdx : dotIdx + 1;
    ref
        .read(problemProgressMapProvider.notifier)
        .recordStepVisited(
          problemId: problem.id,
          dotIndexCompleted: completedDots,
          screenNumber: widget.stepNumber,
        );
  }

  @override
  void dispose() {
    _whatController.dispose();
    _successController.dispose();
    _toolsScrollController
      ..removeListener(_onToolsScroll)
      ..dispose();
    super.dispose();
  }

  void _navigateNextStep(Level4Problem problem, int currentIndex) {
    final steps = problem.stepNumbers;
    final isMuted = ref.read(intakeMutedProvider);
    final audio = ref.read(exploreAudioProvider)..setMuted(isMuted);
    audio.playForwardTone();

    if (currentIndex >= steps.length - 1) {
      ref
          .read(problemProgressMapProvider.notifier)
          .markCompleted(problemId: problem.id, totalDots: problem.totalDots);
      context.go('/onboarding/screen-011/${problem.id}');
    } else {
      final nextStep = steps[currentIndex + 1];
      context.go('/onboarding/walkthrough/${problem.id}/$nextStep');
    }
  }

  @override
  Widget build(BuildContext context) {
    final problem = ProblemCatalog.findById(widget.problemId);
    final steps = problem.stepNumbers;
    final idx = steps.indexOf(widget.stepNumber).clamp(0, steps.length - 1);
    final dotIdx = problem.dotIndexForStep(widget.stepNumber);
    final isPastAllDots = dotIdx >= problem.totalDots;

    final session =
        ref.watch(walkthroughSessionMapProvider)[problem.id] ??
        const WalkthroughSessionState();
    final likedIds = ref.watch(likedProblemIdsProvider);
    final isLiked = likedIds.contains(problem.id);
    final likeCount = problem.baseLikes + (isLiked ? 1 : 0);
    final useMale = ref.watch(userIsMaleAvatarProvider);

    final completedDots = dotIdx.clamp(0, problem.totalDots);
    final int? activeDotIndex = isPastAllDots ? null : dotIdx;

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
          child: Stack(
            fit: StackFit.expand,
            children: [
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WalkthroughTopBar(
                        backLabel: 'Back to Problem Introduction',
                        onBack: () =>
                            context.go('/onboarding/screen-011/${problem.id}'),
                        totalDots: problem.totalDots,
                        completedDots: completedDots,
                        activeDotIndex: activeDotIndex,
                        isLiked: isLiked,
                        likeCount: likeCount,
                        showLikeCounter: true,
                        onToggleLike: () => ref
                            .read(likedProblemIdsProvider.notifier)
                            .toggle(problem.id),
                      ),
                      const SizedBox(height: 12),

                      Expanded(
                        child: switch (widget.stepNumber) {
                          12 => _buildScreen012GoalSelection(
                            problem: problem,
                            idx: idx,
                            session: session,
                            useMale: useMale,
                          ),
                          13 || 14 || 15 => _buildScenarioQuestionScreen(
                            problem: problem,
                            stepNumber: widget.stepNumber,
                            idx: idx,
                            session: session,
                            useMale: useMale,
                          ),
                          16 => _buildScreen016ToolsAndVideos(
                            problem: problem,
                            idx: idx,
                            session: session,
                          ),
                          19 => _buildActionPlanScreen(
                            problem: problem,
                            idx: idx,
                            session: session,
                            useMale: useMale,
                          ),
                          20 => _buildReviewPlanScreen(
                            problem: problem,
                            idx: idx,
                            session: session,
                            useMale: useMale,
                          ),
                          _ => _buildFinalCheckInScreen(
                            problem: problem,
                            idx: idx,
                            useMale: useMale,
                          ),
                        },
                      ),
                    ],
                  ),
                ),
              ),
              if (_activeReactionPopup != null)
                Positioned.fill(
                  child: AnswerReactionPopup(
                    reactionKey: _activeReactionPopup!.reactionKey,
                    isCorrect: _activeReactionPopup!.isCorrect,
                    useMale: useMale,
                    headline: _activeReactionPopup!.headline,
                    justification: _activeReactionPopup!.justification,
                    primaryActionLabel:
                        _activeReactionPopup!.primaryActionLabel,
                    onPrimaryAction: () {
                      setState(() => _activeReactionPopup = null);
                      _navigateNextStep(problem, idx);
                    },
                    onReviewOptions: () =>
                        setState(() => _activeReactionPopup = null),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Screen 012 — "What do you want?"
  Widget _buildScreen012GoalSelection({
    required Level4Problem problem,
    required int idx,
    required WalkthroughSessionState session,
    required bool useMale,
  }) {
    final options = WalkthroughContentCatalog.goalOptionsFor(problem);
    final selectedId = session.selectedGoalId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'What do you want?',
          style: TextStyle(
            fontFamily: TourTypography.sansFamily,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: AppColors.nearBlackText,
          ),
        ),
        const SizedBox(height: 12),

        // Context prompt card with companion avatar
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFDCE5F4)),
            boxShadow: [
              BoxShadow(
                color: AppColors.nearBlackText.withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              EmotionalAvatar(
                emotion: selectedId != null
                    ? AvatarEmotion.happy
                    : AvatarEmotion.neutral,
                useMale: useMale,
                size: 58,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      problem.category.toUpperCase(),
                      style: const TextStyle(
                        fontFamily: TourTypography.sansFamily,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                        color: AppColors.lightBlue,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Choose the goal that matters most right now to tailor your 3 scenarios.',
                      style: TextStyle(
                        fontFamily: TourTypography.sansFamily,
                        fontSize: 13.5,
                        height: 1.35,
                        color: AppColors.nearBlackText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        Expanded(
          child: ListView.separated(
            physics: const BouncingScrollPhysics(),
            itemCount: options.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final opt = options[i];
              final isSelected = selectedId == opt.id;
              return Semantics(
                button: true,
                selected: isSelected,
                child: InkWell(
                  onTap: () {
                    final isMuted = ref.read(intakeMutedProvider);
                    (ref.read(
                      exploreAudioProvider,
                    )..setMuted(isMuted)).playSelectTick();
                    ref
                        .read(walkthroughSessionMapProvider.notifier)
                        .selectGoal(problem.id, opt.id);
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFE3F0FC)
                          : AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.lightBlue
                            : const Color(0xFFD2DCEB),
                        width: isSelected ? 1.8 : 1.1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected
                                ? AppColors.darkBlue
                                : Colors.transparent,
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.darkBlue
                                  : const Color(0xFF9AA8C0),
                              width: 1.8,
                            ),
                          ),
                          child: isSelected
                              ? const Center(
                                  child: Icon(
                                    Icons.circle,
                                    size: 8,
                                    color: AppColors.white,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                opt.title,
                                style: const TextStyle(
                                  fontFamily: TourTypography.sansFamily,
                                  fontSize: 15.2,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.nearBlackText,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                opt.subtitle,
                                style: const TextStyle(
                                  fontFamily: TourTypography.sansFamily,
                                  fontSize: 12.8,
                                  height: 1.34,
                                  color: AppColors.darkGreyText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),

        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: selectedId != null
                  ? AppColors.darkBlue
                  : const Color(0xFFBFCADB),
              foregroundColor: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26),
              ),
            ),
            onPressed: selectedId == null
                ? null
                : () {
                    ref
                        .read(walkthroughSessionMapProvider.notifier)
                        .confirmGoal(problem.id);
                    ref
                        .read(problemProgressMapProvider.notifier)
                        .recordStepVisited(
                          problemId: problem.id,
                          dotIndexCompleted: idx + 1,
                          screenNumber: 12,
                        );
                    _navigateNextStep(problem, idx);
                  },
            child: const Text(
              'Next',
              style: TextStyle(
                fontFamily: TourTypography.sansFamily,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Screens 013, 014, 015 — "Question 1/2/3 of 3"
  Widget _buildScenarioQuestionScreen({
    required Level4Problem problem,
    required int stepNumber,
    required int idx,
    required WalkthroughSessionState session,
    required bool useMale,
  }) {
    final questions = WalkthroughContentCatalog.questionsFor(
      problem,
      session.selectedGoalId,
    );
    final qIndex = (stepNumber - 13).clamp(0, questions.length - 1);
    final question = questions[qIndex];

    final selectedOption = session.selectedOptionByStep[stepNumber];
    final isChecked = session.checkedSteps.contains(stepNumber);
    final isCorrect = isChecked && selectedOption == question.bestIndex;

    final emotion = !isChecked
        ? AvatarEmotion.neutral
        : (isCorrect ? AvatarEmotion.happy : AvatarEmotion.sad);

    const letters = ['A', 'B', 'C', 'D'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Question ${question.questionIndex} of 3',
          style: const TextStyle(
            fontFamily: TourTypography.sansFamily,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: AppColors.nearBlackText,
          ),
        ),
        const SizedBox(height: 12),

        // Scenario card matching Screen 013 reference (Avatar + Situation + Mini Illustration)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: !isChecked
                  ? const Color(0xFFDDE5F3)
                  : (isCorrect
                        ? AppColors.lightBlue
                        : AppColors.coralRed.withValues(alpha: 0.65)),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.nearBlackText.withValues(alpha: 0.06),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              EmotionalAvatar(emotion: emotion, useMale: useMale, size: 60),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  question.situation,
                  style: const TextStyle(
                    fontFamily: TourTypography.sansFamily,
                    fontSize: 13.8,
                    fontWeight: FontWeight.w500,
                    height: 1.32,
                    color: AppColors.nearBlackText,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ScenarioSceneIllustration(kind: question.sceneKind),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Four single-select options A–D anchored in place, with downward feedback below
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < question.options.length; i++) ...[
                  _ScenarioOptionCard(
                    letter: letters[i],
                    text: question.options[i],
                    isSelected: selectedOption == i,
                    isChecked: isChecked,
                    isBestAnswer: i == question.bestIndex,
                    onTap: isChecked
                        ? null
                        : () {
                            final isMuted = ref.read(intakeMutedProvider);
                            final audio = ref.read(exploreAudioProvider)
                              ..setMuted(isMuted);
                            final pickedCorrect = i == question.bestIndex;
                            if (pickedCorrect) {
                              audio.playCheerChime();
                              HapticFeedback.lightImpact();
                            } else {
                              audio.playWrongTone();
                              HapticFeedback.selectionClick();
                            }
                            final notifier = ref.read(
                              walkthroughSessionMapProvider.notifier,
                            );
                            notifier.selectAnswer(
                              problemId: problem.id,
                              stepNumber: stepNumber,
                              optionIndex: i,
                            );
                            notifier.checkAnswer(
                              problemId: problem.id,
                              stepNumber: stepNumber,
                            );
                            ref
                                .read(problemProgressMapProvider.notifier)
                                .recordStepVisited(
                                  problemId: problem.id,
                                  dotIndexCompleted:
                                      problem.dotIndexForStep(stepNumber) + 1,
                                  screenNumber: stepNumber,
                                );
                            setState(() {
                              _activeReactionPopup = _AnswerPopupData(
                                reactionKey: '${problem.id}_${stepNumber}_$i',
                                isCorrect: pickedCorrect,
                                headline: pickedCorrect
                                    ? question.cheerMessage
                                    : 'Not quite — here is why',
                                justification: question.justificationFor(i),
                                primaryActionLabel: question.questionIndex < 3
                                    ? 'Next Question'
                                    : 'Tools & Videos',
                              );
                            });
                          },
                  ),
                  const SizedBox(height: 8),
                ],
                if (isChecked) ...[
                  const SizedBox(height: 4),
                  _PoppingReactionCard(
                    stepKey: '${stepNumber}_$selectedOption',
                    isCorrect: isCorrect,
                    useMale: useMale,
                    headline: isCorrect
                        ? question.cheerMessage
                        : 'Not quite — here is why',
                    justification: question.justificationFor(selectedOption),
                  ),
                  const SizedBox(height: 4),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isChecked
                  ? AppColors.darkBlue
                  : const Color(0xFFBFCADB),
              foregroundColor: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26),
              ),
            ),
            onPressed: isChecked ? () => _navigateNextStep(problem, idx) : null,
            child: const Text(
              'Next',
              style: TextStyle(
                fontFamily: TourTypography.sansFamily,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Screen 016 — Tools & Videos (practical tools + curated YouTube Shorts)
  Widget _buildScreen016ToolsAndVideos({
    required Level4Problem problem,
    required int idx,
    required WalkthroughSessionState session,
  }) {
    final bundle = WalkthroughContentCatalog.resourcesFor(
      problem,
      session.selectedGoalId,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tools & Videos',
          style: TextStyle(
            fontFamily: TourTypography.sansFamily,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: AppColors.nearBlackText,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Explore optional tools and short clips linked to this topic, or jump straight to your action plan.',
          style: TextStyle(
            fontFamily: TourTypography.sansFamily,
            fontSize: 13.8,
            height: 1.38,
            color: AppColors.darkGreyText,
          ),
        ),
        const SizedBox(height: 14),

        Expanded(
          child: SingleChildScrollView(
            key: PageStorageKey<String>('tools_videos_${problem.id}'),
            controller: _toolsScrollController,
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PRACTICAL TOOLS',
                  style: TextStyle(
                    fontFamily: TourTypography.sansFamily,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: AppColors.darkBlue,
                  ),
                ),
                const SizedBox(height: 9),
                for (final tool in bundle.tools) ...[
                  _PressableResourceTile(
                    onTap: () {
                      final isMuted = ref.read(intakeMutedProvider);
                      (ref.read(
                        exploreAudioProvider,
                      )..setMuted(isMuted)).playForwardTone();
                      context.push(
                        '/onboarding/screen-017/${problem.id}/${tool.id}',
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFDCE5F4)),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.nearBlackText.withValues(
                              alpha: 0.05,
                            ),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE7EFFC),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(
                              tool.icon,
                              size: 22,
                              color: AppColors.darkBlue,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        tool.title,
                                        style: const TextStyle(
                                          fontFamily: TourTypography.sansFamily,
                                          fontSize: 14.8,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.nearBlackText,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEEF3FB),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        tool.durationLabel,
                                        style: const TextStyle(
                                          fontFamily: TourTypography.sansFamily,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.darkBlue,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  tool.helpsWith,
                                  style: const TextStyle(
                                    fontFamily: TourTypography.sansFamily,
                                    fontSize: 12.8,
                                    height: 1.36,
                                    color: AppColors.darkGreyText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: Color(0xFF7B8BA8),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 8),

                const Text(
                  'CURATED YOUTUBE SHORTS',
                  style: TextStyle(
                    fontFamily: TourTypography.sansFamily,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: AppColors.coralRed,
                  ),
                ),
                const SizedBox(height: 9),
                for (final video in bundle.videos) ...[
                  _PressableResourceTile(
                    onTap: () {
                      final isMuted = ref.read(intakeMutedProvider);
                      (ref.read(
                        exploreAudioProvider,
                      )..setMuted(isMuted)).playForwardTone();
                      context.push(
                        '/onboarding/screen-018/${problem.id}/${video.id}',
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFDCE5F4)),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.nearBlackText.withValues(
                              alpha: 0.05,
                            ),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 56,
                            height: 76,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [AppColors.darkBlue, video.accentColor],
                              ),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: AppColors.white.withValues(
                                      alpha: 0.90,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.play_arrow_rounded,
                                    size: 18,
                                    color: AppColors.nearBlackText,
                                  ),
                                ),
                                Positioned(
                                  bottom: 5,
                                  child: Text(
                                    '0:${video.durationSeconds.toString().padLeft(2, '0')}',
                                    style: const TextStyle(
                                      fontFamily: TourTypography.sansFamily,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  video.creator.toUpperCase(),
                                  style: const TextStyle(
                                    fontFamily: TourTypography.sansFamily,
                                    fontSize: 9.8,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                    color: AppColors.coralRed,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  video.title,
                                  style: const TextStyle(
                                    fontFamily: TourTypography.sansFamily,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.nearBlackText,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  video.helpsWith,
                                  style: const TextStyle(
                                    fontFamily: TourTypography.sansFamily,
                                    fontSize: 12.6,
                                    height: 1.35,
                                    color: AppColors.darkGreyText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: Color(0xFF7B8BA8),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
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
            onPressed: () {
              ref
                  .read(problemProgressMapProvider.notifier)
                  .recordStepVisited(
                    problemId: problem.id,
                    dotIndexCompleted: problem.dotIndexForStep(16) + 1,
                    screenNumber: 16,
                  );
              _navigateNextStep(problem, idx);
            },
            child: const Text(
              'Next',
              style: TextStyle(
                fontFamily: TourTypography.sansFamily,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Screen 019 — Build Your Action Plan (styled after reference Screen)
  Widget _buildActionPlanScreen({
    required Level4Problem problem,
    required int idx,
    required WalkthroughSessionState session,
    required bool useMale,
  }) {
    final date = session.actionDate ?? DateTime(2026, 12, 8);
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final dateLabel = '${months[date.month - 1]} ${date.day}, ${date.year}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Build Your Action Plan',
          style: TextStyle(
            fontFamily: TourTypography.sansFamily,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: AppColors.nearBlackText,
          ),
        ),
        const SizedBox(height: 12),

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
                        emotion: AvatarEmotion.neutral,
                        useMale: useMale,
                        size: 56,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Write it down, pick a time, and define success.',
                          style: TextStyle(
                            fontFamily: TourTypography.sansFamily,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                            color: AppColors.nearBlackText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                const Text(
                  'What will you do next?',
                  style: TextStyle(
                    fontFamily: TourTypography.sansFamily,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.nearBlackText,
                  ),
                ),
                const SizedBox(height: 7),
                TextField(
                  controller: _whatController,
                  onChanged: (v) {
                    if (_showWhatError && v.trim().isNotEmpty) {
                      setState(() => _showWhatError = false);
                    }
                    ref
                        .read(walkthroughSessionMapProvider.notifier)
                        .updateActionPlan(problemId: problem.id, actionWhat: v);
                  },
                  decoration: InputDecoration(
                    hintText: 'e.g., Speak up once during our team meeting',
                    hintStyle: const TextStyle(
                      fontFamily: TourTypography.sansFamily,
                      fontSize: 13.5,
                      color: Color(0xFF7B879B),
                    ),
                    filled: true,
                    fillColor: AppColors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: _showWhatError
                            ? AppColors.coralRed
                            : const Color(0xFFBFC8D8),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: _showWhatError
                            ? AppColors.coralRed
                            : const Color(0xFFBFC8D8),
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
                if (_showWhatError)
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'Please describe your next step',
                          style: TextStyle(
                            fontFamily: TourTypography.sansFamily,
                            fontSize: 12,
                            color: AppColors.coralRed,
                          ),
                        ),
                        SizedBox(width: 5),
                        Icon(
                          Icons.error_rounded,
                          size: 16,
                          color: AppColors.coralRed,
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 15),

                const Text(
                  'When will you do it?',
                  style: TextStyle(
                    fontFamily: TourTypography.sansFamily,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.nearBlackText,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: date,
                            firstDate: DateTime(2024),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null && mounted) {
                            ref
                                .read(walkthroughSessionMapProvider.notifier)
                                .updateActionPlan(
                                  problemId: problem.id,
                                  actionDate: picked,
                                );
                          }
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFBFC8D8)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  dateLabel,
                                  style: const TextStyle(
                                    fontFamily: TourTypography.sansFamily,
                                    fontSize: 13.5,
                                    color: AppColors.nearBlackText,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 17,
                                color: AppColors.darkBlue,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: const TimeOfDay(hour: 15, minute: 0),
                        );
                        if (picked != null && mounted) {
                          ref
                              .read(walkthroughSessionMapProvider.notifier)
                              .updateActionPlan(
                                problemId: problem.id,
                                actionTimeLabel: picked.format(context),
                              );
                        }
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF0FA),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFD0DBEE)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.access_time_filled_rounded,
                              size: 16,
                              color: AppColors.darkBlue,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              session.actionTimeLabel ?? 'Pick time',
                              style: const TextStyle(
                                fontFamily: TourTypography.sansFamily,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.nearBlackText,
                              ),
                            ),
                            if (session.actionTimeLabel != null) ...[
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: () => ref
                                    .read(
                                      walkthroughSessionMapProvider.notifier,
                                    )
                                    .updateActionPlan(
                                      problemId: problem.id,
                                      clearActionTime: true,
                                    ),
                                child: const Icon(
                                  Icons.cancel_rounded,
                                  size: 16,
                                  color: Color(0xFF9AA8C0),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),

                const Text(
                  "How will you know you've done it?",
                  style: TextStyle(
                    fontFamily: TourTypography.sansFamily,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.nearBlackText,
                  ),
                ),
                const SizedBox(height: 7),
                TextField(
                  controller: _successController,
                  maxLines: 3,
                  onChanged: (v) => ref
                      .read(walkthroughSessionMapProvider.notifier)
                      .updateActionPlan(
                        problemId: problem.id,
                        actionSuccess: v,
                      ),
                  decoration: InputDecoration(
                    hintText: 'e.g., I will have completed the first draft and sent it to my mentor.',
                    hintStyle: const TextStyle(
                      fontFamily: TourTypography.sansFamily,
                      fontSize: 13.5,
                      color: Color(0xFF7B879B),
                    ),
                    filled: true,
                    fillColor: AppColors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFBFC8D8)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFBFC8D8)),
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
            onPressed: () {
              if (_whatController.text.trim().isEmpty) {
                setState(() => _showWhatError = true);
                return;
              }
              _navigateNextStep(problem, idx);
            },
            child: const Text(
              'Next',
              style: TextStyle(
                fontFamily: TourTypography.sansFamily,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Screen 020 — Review Your Action Plan (styled after reference Screen)
  Widget _buildReviewPlanScreen({
    required Level4Problem problem,
    required int idx,
    required WalkthroughSessionState session,
    required bool useMale,
  }) {
    final actionText = session.actionWhat.trim().isNotEmpty
        ? session.actionWhat.trim()
        : problem.takeaway;
    final date = session.actionDate ?? DateTime(2026, 12, 8);
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final timingText = session.actionTimeLabel != null
        ? '${months[date.month - 1]} ${date.day}, ${date.year} at ${session.actionTimeLabel}'
        : '${months[date.month - 1]} ${date.day}, ${date.year}';
    final successText = session.actionSuccess.trim().isNotEmpty
        ? session.actionSuccess.trim()
        : 'Sharing one concrete step and logging how it felt afterward.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Review Your\nAction Plan',
          style: TextStyle(
            fontFamily: TourTypography.sansFamily,
            fontSize: 26,
            fontWeight: FontWeight.w700,
            height: 1.15,
            letterSpacing: -0.4,
            color: AppColors.nearBlackText,
          ),
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            EmotionalAvatar(
              emotion: AvatarEmotion.happy,
              useMale: useMale,
              size: 56,
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                "Here is your customized plan!\nLet's make sure it looks perfect.",
                style: TextStyle(
                  fontFamily: TourTypography.sansFamily,
                  fontSize: 14.5,
                  height: 1.35,
                  color: AppColors.nearBlackText,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.nearBlackText.withValues(alpha: 0.07),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ReviewPlanRow(
                    icon: Icons.mic_none_rounded,
                    title: 'Action',
                    body: actionText,
                  ),
                  const SizedBox(height: 16),
                  _ReviewPlanRow(
                    icon: Icons.calendar_month_rounded,
                    title: 'Planned timing',
                    body: timingText,
                  ),
                  const SizedBox(height: 16),
                  _ReviewPlanRow(
                    icon: Icons.workspace_premium_outlined,
                    title: 'Success criterion',
                    body: successText,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 50,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.nearBlackText,
                    side: const BorderSide(
                      color: AppColors.darkBlue,
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  onPressed: () =>
                      context.go('/onboarding/walkthrough/${problem.id}/19'),
                  child: const Text(
                    'Edit plan',
                    style: TextStyle(
                      fontFamily: TourTypography.sansFamily,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.nearBlackText,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  onPressed: () => _navigateNextStep(problem, idx),
                  child: const Text(
                    'Next',
                    style: TextStyle(
                      fontFamily: TourTypography.sansFamily,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Screen 021 — Final Check-in & Complete
  Widget _buildFinalCheckInScreen({
    required Level4Problem problem,
    required int idx,
    required bool useMale,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'You Are Ready!',
          style: TextStyle(
            fontFamily: TourTypography.sansFamily,
            fontSize: 25,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: AppColors.nearBlackText,
          ),
        ),
        const SizedBox(height: 14),

        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFDCE5F4)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.nearBlackText.withValues(alpha: 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                EmotionalAvatar(
                  emotion: AvatarEmotion.happy,
                  useMale: useMale,
                  size: 86,
                ),
                const SizedBox(height: 16),
                Text(
                  problem.statement,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: TourTypography.sansFamily,
                    fontSize: 17.5,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                    color: AppColors.nearBlackText,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  problem.takeaway,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: TourTypography.sansFamily,
                    fontSize: 14,
                    height: 1.42,
                    color: AppColors.darkGreyText,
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
            onPressed: () => _navigateNextStep(problem, idx),
            child: const Text(
              'Complete Screen021',
              style: TextStyle(
                fontFamily: TourTypography.sansFamily,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ScenarioOptionCard extends StatelessWidget {
  const _ScenarioOptionCard({
    required this.letter,
    required this.text,
    required this.isSelected,
    required this.isChecked,
    required this.isBestAnswer,
    required this.onTap,
  });

  final String letter;
  final String text;
  final bool isSelected;
  final bool isChecked;
  final bool isBestAnswer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Color bg = AppColors.white;
    Color border = const Color(0xFFC9D3E3);
    double borderWidth = 1.2;

    if (!isChecked) {
      if (isSelected) {
        bg = const Color(0xFFE3F1FC);
        border = AppColors.lightBlue;
        borderWidth = 1.8;
      }
    } else {
      if (isBestAnswer) {
        bg = const Color(0xFFE3F1FC);
        border = AppColors.darkBlue;
        borderWidth = 2.0;
      } else if (isSelected) {
        bg = AppColors.coralRed.withValues(alpha: 0.08);
        border = AppColors.coralRed;
        borderWidth = 1.8;
      }
    }

    Widget? trailing;
    if (!isChecked && isSelected) {
      trailing = Container(
        width: 24,
        height: 24,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.lightBlue,
        ),
        child: const Icon(
          Icons.check_rounded,
          size: 15,
          color: AppColors.white,
        ),
      );
    } else if (isChecked && isBestAnswer) {
      trailing = Container(
        width: 24,
        height: 24,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.darkBlue,
        ),
        child: const Icon(
          Icons.check_rounded,
          size: 15,
          color: AppColors.white,
        ),
      );
    } else if (isChecked && isSelected && !isBestAnswer) {
      trailing = Container(
        width: 24,
        height: 24,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.coralRed,
        ),
        child: const Icon(
          Icons.close_rounded,
          size: 15,
          color: AppColors.white,
        ),
      );
    }

    return Semantics(
      button: onTap != null,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: borderWidth),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      fontFamily: TourTypography.sansFamily,
                      fontSize: 14.2,
                      height: 1.28,
                      color: AppColors.nearBlackText,
                    ),
                    children: [
                      TextSpan(
                        text: '$letter. ',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(
                        text: text,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
              if (isChecked && (isBestAnswer || isSelected)) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isBestAnswer
                        ? AppColors.darkBlue
                        : AppColors.coralRed,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    isBestAnswer
                        ? (isSelected ? 'Best · Yours' : 'Best answer')
                        : 'Your choice',
                    style: const TextStyle(
                      fontFamily: TourTypography.sansFamily,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ],
              if (trailing != null) ...[const SizedBox(width: 8), trailing],
            ],
          ),
        ),
      ),
    );
  }
}

class _PoppingReactionCard extends StatelessWidget {
  const _PoppingReactionCard({
    required this.stepKey,
    required this.isCorrect,
    required this.useMale,
    required this.headline,
    required this.justification,
  });

  final String stepKey;
  final bool isCorrect;
  final bool useMale;
  final String headline;
  final String justification;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey<String>(stepKey),
      tween: Tween(begin: 0.78, end: 1.0),
      duration: const Duration(milliseconds: 420),
      curve: Curves.elasticOut,
      builder: (context, scale, child) {
        return Opacity(
          opacity: ((scale - 0.78) / 0.22).clamp(0.0, 1.0),
          child: Transform.scale(scale: scale, child: child),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: isCorrect
              ? const Color(0xFFE3F1FC)
              : AppColors.coralRed.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCorrect
                ? AppColors.lightBlue
                : AppColors.coralRed.withValues(alpha: 0.70),
            width: 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color: (isCorrect ? AppColors.lightBlue : AppColors.coralRed)
                  .withValues(alpha: 0.14),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            EmotionalAvatar(
              emotion: isCorrect ? AvatarEmotion.happy : AvatarEmotion.sad,
              useMale: useMale,
              size: 52,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    headline,
                    style: TextStyle(
                      fontFamily: TourTypography.sansFamily,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: isCorrect
                          ? AppColors.darkBlue
                          : AppColors.coralRed,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    justification,
                    style: const TextStyle(
                      fontFamily: TourTypography.sansFamily,
                      fontSize: 12.5,
                      height: 1.36,
                      color: AppColors.nearBlackText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewPlanRow extends StatelessWidget {
  const _ReviewPlanRow({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.coralRed.withValues(alpha: 0.16),
          ),
          child: Icon(icon, size: 21, color: AppColors.coralRed),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: TourTypography.sansFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.nearBlackText,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                body,
                style: const TextStyle(
                  fontFamily: TourTypography.sansFamily,
                  fontSize: 14,
                  height: 1.38,
                  color: AppColors.nearBlackText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PressableResourceTile extends StatefulWidget {
  const _PressableResourceTile({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  State<_PressableResourceTile> createState() => _PressableResourceTileState();
}

class _PressableResourceTileState extends State<_PressableResourceTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 85),
      curve: Curves.easeOutCubic,
      child: Listener(
        onPointerDown: (_) => setState(() => _pressed = true),
        onPointerUp: (_) => setState(() => _pressed = false),
        onPointerCancel: (_) => setState(() => _pressed = false),
        child: GestureDetector(onTap: widget.onTap, child: widget.child),
      ),
    );
  }
}
