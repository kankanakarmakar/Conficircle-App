import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/animation/timeline.dart';
import '../../../../core/constants/assets.dart';
import '../../../../core/theme/tour_tokens.dart';
import '../../../../core/widgets/phone_viewport_shell.dart';
import '../audio/tour_audio_service.dart';
import 'heroes/screen_002_hero.dart';
import 'heroes/screen_003_hero.dart';
import 'heroes/screen_004_hero.dart';
import 'heroes/screen_005_hero.dart';
import 'heroes/screen_006_hero.dart';
import 'hero_frame.dart';
import 'tour_eyebrow_chip.dart';
import 'wave_progress_indicator.dart';

enum _TransitionMode { none, slideNext, crossfadeSkip }

/// Copy and metadata for Screens 002–006.
class _TourPageSpec {
  const _TourPageSpec({
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.stepNumber,
  });

  final String eyebrow;
  final String title;
  final String body;
  final int stepNumber;
}

const List<_TourPageSpec> _tourPages = [
  _TourPageSpec(
    eyebrow: 'QUICK TOUR · 1 OF 4',
    title: 'Find help with a problem',
    body: 'Start with a specific challenge, like feeling nervous in meetings, and discover practical ways to address it.',
    stepNumber: 1,
  ),
  _TourPageSpec(
    eyebrow: 'QUICK TOUR · 2 OF 4',
    title: 'Take a small step with Quick Actions',
    body: 'A Quick Action helps you practise something useful in a few minutes, like preparing one point to raise at your next meeting.',
    stepNumber: 2,
  ),
  _TourPageSpec(
    eyebrow: 'QUICK TOUR · 3 OF 4',
    title: 'Work through a decision with interactive tools.',
    body: 'Weigh what matters to you before you decide, like taking on a stretch assignment or focusing on your current responsibilities.',
    stepNumber: 3,
  ),
  _TourPageSpec(
    eyebrow: 'QUICK TOUR · 4 OF 4',
    title: 'Discover where to focus with My Confi',
    body: 'My Confi is an optional assessment that helps you reflect on where you are now and decide which areas deserve more attention.',
    stepNumber: 4,
  ),
  _TourPageSpec(
    eyebrow: 'YOU ARE ALL SET',
    title: 'Start exploring.',
    body: 'Take your first practical step today. No pressure, just progress.',
    stepNumber: 5,
  ),
];

/// Linear Quick Tour state machine hosting preloaded Screens 002–006 inside
/// a mobile-first `390 x 844` phone container centred on desktop.
class TourShell extends StatefulWidget {
  const TourShell({
    super.key,
    this.initialPage = 0,
    this.initialMuted = false,
    this.playEntranceTone = false,
    this.audioService,
  });

  /// `0` = Screen002, `1` = Screen003, `2` = Screen004, `3` = Screen005, `4` = Screen006.
  final int initialPage;
  final bool initialMuted;
  final bool playEntranceTone;
  final TourAudioService? audioService;

  @override
  State<TourShell> createState() => _TourShellState();
}

class _TourShellState extends State<TourShell> with TickerProviderStateMixin {
  static const Curve _slideCurve = Cubic(0.22, 1.0, 0.36, 1.0);

  late final TourAudioService _audio;
  late final bool _ownsAudio;
  late final AnimationController _transitionController;
  late final AnimationController _heroEntranceController;
  late final AnimationController _idleController;
  late final AnimationController _arrowNudgeController;
  late final AnimationController _pressController;
  late final AnimationController _finalPressController;
  late final FocusNode _keyboardFocus;

  int _currentIndex = 0;
  int? _outgoingIndex;
  _TransitionMode _mode = _TransitionMode.none;
  bool _isMuted = false;
  bool _reducedMotion = false;
  double _dragDeltaX = 0.0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialPage.clamp(0, 4);
    _isMuted = widget.initialMuted;
    _ownsAudio = widget.audioService == null;
    _audio = widget.audioService ?? TourAudioService();
    _audio.setMuted(_isMuted);
    if (widget.playEntranceTone && !_isMuted) {
      _audio.playForwardTone();
    }
    _keyboardFocus = FocusNode();

    _transitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    )..addStatusListener(_onTransitionStatus);

    _heroEntranceController = AnimationController(
      vsync: this,
      duration: _heroDurationFor(_currentIndex),
    );

    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    _arrowNudgeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 90),
    );

    _finalPressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  Duration _heroDurationFor(int index) => switch (index) {
    2 => const Duration(milliseconds: 3200),
    3 => const Duration(milliseconds: 2400),
    _ => const Duration(milliseconds: 1100),
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    precacheImage(
      ResizeImage(const AssetImage(AppAssets.avatarFemale), width: 460),
      context,
    );
    precacheImage(
      ResizeImage(const AssetImage(AppAssets.avatarMale), width: 256),
      context,
    );
    precacheImage(const AssetImage(AppAssets.quickTour2Scene), context);

    if (_reducedMotion) {
      _heroEntranceController.value = 1.0;
      _idleController.stop();
      _arrowNudgeController.stop();
    } else {
      if (!_heroEntranceController.isAnimating &&
          _heroEntranceController.value == 0.0) {
        _heroEntranceController.forward();
      }
      if (!_idleController.isAnimating) {
        _idleController.repeat();
      }
      if (!_arrowNudgeController.isAnimating) {
        _arrowNudgeController.repeat();
      }
    }
  }

  void _onTransitionStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      setState(() {
        _outgoingIndex = null;
        _mode = _TransitionMode.none;
      });
      _startHeroEntrance();
    }
  }

  void _startHeroEntrance() {
    if (_reducedMotion) {
      _heroEntranceController.value = 1.0;
      return;
    }
    _heroEntranceController.duration = _heroDurationFor(_currentIndex);
    _heroEntranceController.forward(from: 0.0);
  }

  void _handleNext() {
    if (_currentIndex >= 4) return;
    final target = _currentIndex + 1;

    // Guard against double-tap on identical in-flight target.
    if (_mode != _TransitionMode.none && _currentIndex == target) return;

    final isFinalNext = _currentIndex == 3 && target == 4;
    if (!_reducedMotion) {
      if (isFinalNext) {
        _finalPressController.forward(from: 0.0);
      } else {
        _pressController.forward(from: 0.0).then((_) {
          if (mounted) _pressController.reverse();
        });
      }
    }

    // Play forward tone ONLY on 002->003, 003->004, 004->005. Final Next plays arrival cue on 006.
    if (!isFinalNext) {
      _audio.playForwardTone();
    } else {
      _audio.stopAllImmediate();
    }

    _beginTransition(
      targetIndex: target,
      mode: _TransitionMode.slideNext,
      onCompleteArrival: isFinalNext ? _audio.playArrivalCueOnce : null,
    );
  }

  void _handleSkip() {
    if (_currentIndex == 4) return;
    if (_mode == _TransitionMode.crossfadeSkip && _currentIndex == 4) return;

    _audio.playArrivalCueOnce();
    _beginTransition(targetIndex: 4, mode: _TransitionMode.crossfadeSkip);
  }

  void _beginTransition({
    required int targetIndex,
    required _TransitionMode mode,
    VoidCallback? onCompleteArrival,
  }) {
    final prev = _currentIndex;
    _heroEntranceController.stop();

    setState(() {
      _outgoingIndex = prev;
      _currentIndex = targetIndex;
      _mode = mode;
    });

    final durationMs = _reducedMotion
        ? 120
        : (mode == _TransitionMode.crossfadeSkip ? 220 : 280);
    _transitionController.duration = Duration(milliseconds: durationMs);
    _transitionController.forward(from: 0.0).then((_) {
      if (mounted && onCompleteArrival != null) {
        onCompleteArrival();
      }
    });
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
    });
    _audio.setMuted(_isMuted);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.arrowRight ||
        event.logicalKey == LogicalKeyboardKey.enter) {
      if (_currentIndex < 4) {
        _handleNext();
        return KeyEventResult.handled;
      }
    } else if (event.logicalKey == LogicalKeyboardKey.escape) {
      if (_currentIndex < 4) {
        _handleSkip();
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    _transitionController.removeStatusListener(_onTransitionStatus);
    _transitionController.dispose();
    _heroEntranceController.dispose();
    _idleController.dispose();
    _arrowNudgeController.dispose();
    _pressController.dispose();
    _finalPressController.dispose();
    _keyboardFocus.dispose();
    if (_ownsAudio) {
      _audio.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tourBody = Focus(
      focusNode: _keyboardFocus,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _transitionController,
          _heroEntranceController,
          _idleController,
          _arrowNudgeController,
          _pressController,
          _finalPressController,
        ]),
        builder: (context, _) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final t = _transitionController.value;
              final curved = _slideCurve.transform(t);

              return GestureDetector(
                behavior: HitTestBehavior.translucent,
                onHorizontalDragStart: (_) => _dragDeltaX = 0.0,
                onHorizontalDragUpdate: (d) => _dragDeltaX += d.delta.dx,
                onHorizontalDragEnd: (d) {
                  if (_currentIndex < 4 &&
                      (_dragDeltaX < -42 || (d.primaryVelocity ?? 0) < -300)) {
                    _handleNext();
                  }
                },
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_outgoingIndex != null && _mode != _TransitionMode.none)
                      _buildTransitioningOutgoing(
                        index: _outgoingIndex!,
                        width: w,
                        progress: curved,
                        rawT: t,
                      ),
                    _buildTransitioningIncoming(
                      index: _currentIndex,
                      width: w,
                      progress: curved,
                      rawT: t,
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );

    return PhoneViewportShell(
      child: Scaffold(
        backgroundColor: TourColors.white,
        body: SafeArea(child: tourBody),
      ),
    );
  }

  Widget _buildTransitioningOutgoing({
    required int index,
    required double width,
    required double progress,
    required double rawT,
  }) {
    if (_mode == _TransitionMode.crossfadeSkip || _reducedMotion) {
      return Opacity(
        opacity: (1.0 - rawT).clamp(0.0, 1.0),
        child: _buildPage(index: index, isActive: false),
      );
    }
    return Transform.translate(
      offset: Offset(-width * 0.24 * progress, 0),
      child: Opacity(
        opacity: (1.0 - 0.4 * progress).clamp(0.0, 1.0),
        child: _buildPage(index: index, isActive: false),
      ),
    );
  }

  Widget _buildTransitioningIncoming({
    required int index,
    required double width,
    required double progress,
    required double rawT,
  }) {
    if (_mode == _TransitionMode.none) {
      return _buildPage(index: index, isActive: true);
    }
    if (_mode == _TransitionMode.crossfadeSkip || _reducedMotion) {
      return Opacity(
        opacity: rawT.clamp(0.0, 1.0),
        child: _buildPage(index: index, isActive: true),
      );
    }
    final textAlpha = evalInterval(rawT, 0.40, 0.85, curve: Curves.easeOut);
    return Transform.translate(
      offset: Offset(width * (1.0 - progress), 0),
      child: _buildPage(
        index: index,
        isActive: true,
        textOpacity: textAlpha.clamp(0.35, 1.0),
      ),
    );
  }

  Widget _buildPage({
    required int index,
    required bool isActive,
    double textOpacity = 1.0,
  }) {
    final spec = _tourPages[index];
    final heroVal = isActive ? _heroEntranceController.value : 1.0;
    final idleVal = _idleController.value;
    final isDestination006 = index == 4;

    // Uniform progress position across 002..005 (steps 1..4).
    final waveProgress = index.clamp(0, 3) / 3.0;

    final heroChild = switch (index) {
      0 => Screen002Hero(entranceValue: heroVal, idlePulseValue: idleVal),
      1 => Screen003Hero(entranceValue: heroVal, idlePulseValue: idleVal),
      2 => Screen004Hero(
        entranceValue: heroVal,
        onBubbleLandSound: isActive ? _audio.playBubblePop : null,
        onBeamSettleSound: isActive ? _audio.playBeamTick : null,
        onSparkleSound: isActive ? _audio.playSparkle : null,
      ),
      3 => Screen005Hero(
        entranceValue: heroVal,
        idleValue: idleVal,
        onCompleteSound: isActive ? _audio.playSparkle : null,
      ),
      _ => Screen006Hero(entranceValue: heroVal, idleWaveValue: idleVal),
    };

    return Container(
      color: TourColors.white,
      child: Column(
        children: [
          // Top rounded navy hero (~58% height)
          Expanded(
            flex: 58,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: HeroFrame(
                isMuted: _isMuted,
                onToggleMute: _toggleMute,
                onSkip: isDestination006 ? null : _handleSkip,
                entranceProgress: isActive && _mode == _TransitionMode.none
                    ? (0.98 + 0.02 * evalInterval(heroVal, 0.0, 0.25))
                    : 1.0,
                child: heroChild,
              ),
            ),
          ),

          // Bottom white sheet with grab handle, chip, copy, and progress + Next CTA
          Expanded(
            flex: 42,
            child: isDestination006
                ? _DestinationBottomSheet(
                    spec: spec,
                    textOpacity: textOpacity,
                    onStartExploring: () =>
                        context.go('/onboarding/screen-007'),
                  )
                : Padding(
                    padding: const EdgeInsets.fromLTRB(24, 10, 20, 18),
                    child: Opacity(
                      opacity: textOpacity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Container(
                              width: 36,
                              height: 4,
                              decoration: BoxDecoration(
                                color: TourColors.grabHandle,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TourEyebrowChip(label: spec.eyebrow),
                                  const SizedBox(height: 10),
                                  Text(spec.title, style: TourTypography.title),
                                  const SizedBox(height: 8),
                                  Text(spec.body, style: TourTypography.body),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: WaveProgressIndicator(
                                  stepNumber: spec.stepNumber,
                                  progress: waveProgress,
                                ),
                              ),
                              const SizedBox(width: 12),
                              _NextPillButton(
                                isFinalStep: index == 3,
                                nudgeProgress: _arrowNudgeController.value,
                                pressProgress: _pressController.value,
                                finalRippleProgress:
                                    _finalPressController.value,
                                onPressedDown: _handleNext,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _DestinationBottomSheet extends StatelessWidget {
  const _DestinationBottomSheet({
    required this.spec,
    required this.textOpacity,
    required this.onStartExploring,
  });

  final _TourPageSpec spec;
  final double textOpacity;
  final VoidCallback onStartExploring;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 22),
      child: Opacity(
        opacity: textOpacity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      TourEyebrowChip(label: spec.eyebrow),
                      const SizedBox(height: 12),
                      Text(
                        spec.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: TourTypography.sansFamily,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: TourColors.inkNavy,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        spec.body,
                        textAlign: TextAlign.center,
                        style: TourTypography.body,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Semantics(
              button: true,
              label: 'Start Exploring',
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
                  onPressed: onStartExploring,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Start Exploring',
                        style: TextStyle(
                          fontFamily: TourTypography.sansFamily,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 10),
                      Icon(Icons.arrow_forward_rounded, size: 19),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NextPillButton extends StatelessWidget {
  const _NextPillButton({
    required this.isFinalStep,
    required this.nudgeProgress,
    required this.pressProgress,
    required this.finalRippleProgress,
    required this.onPressedDown,
  });

  final bool isFinalStep;
  final double nudgeProgress;
  final double pressProgress;
  final double finalRippleProgress;
  final VoidCallback onPressedDown;

  @override
  Widget build(BuildContext context) {
    // Smooth 3px right arrow nudge at the end of every 3s idle cycle.
    var arrowDx = 0.0;
    if (nudgeProgress > 0.78) {
      final u = ((nudgeProgress - 0.78) / 0.22).clamp(0.0, 1.0);
      final tri = u <= 0.5 ? u * 2.0 : (1.0 - u) * 2.0;
      arrowDx = 3.0 * Curves.easeInOut.transform(tri);
    }

    // Press scale: 0.96 normally (90ms), 0.94 on final step (300ms).
    final double scale;
    if (isFinalStep && finalRippleProgress > 0.0) {
      final tri = finalRippleProgress <= 0.35
          ? finalRippleProgress / 0.35
          : (1.0 - finalRippleProgress) / 0.65;
      scale = 1.0 - 0.06 * Curves.easeOut.transform(tri.clamp(0.0, 1.0));
    } else {
      scale = 1.0 - 0.04 * pressProgress;
    }

    return Semantics(
      button: true,
      label: 'Next',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Listener(
          onPointerDown: (_) => onPressedDown(),
          child: SizedBox(
            height: 46,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                if (isFinalStep && finalRippleProgress > 0.0)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Transform.scale(
                        scale: 1.0 + finalRippleProgress * 0.45,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(23),
                            border: Border.all(
                              color: TourColors.coral.withValues(
                                alpha: (1.0 - finalRippleProgress) * 0.85,
                              ),
                              width: 2.2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                Transform.scale(
                  scale: scale,
                  child: Container(
                    height: 46,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: TourColors.heroNavy,
                      borderRadius: BorderRadius.circular(23),
                      boxShadow: [
                        BoxShadow(
                          color: TourColors.coral.withValues(alpha: 0.26),
                          blurRadius: 14,
                          spreadRadius: 1,
                          offset: const Offset(0, 3),
                        ),
                        BoxShadow(
                          color: TourColors.heroNavy.withValues(alpha: 0.22),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Next',
                          style: TextStyle(
                            fontFamily: TourTypography.sansFamily,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: TourColors.white,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Transform.translate(
                          offset: Offset(arrowDx, 0),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 17,
                            color: TourColors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
