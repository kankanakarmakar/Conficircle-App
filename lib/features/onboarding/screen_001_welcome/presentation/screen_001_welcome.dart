import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/assets.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/constants/durations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/intro_audio_player.dart';
import '../animation/screen_001_timeline.dart';
import '../controller/screen_001_controller.dart';
import '../widgets/avatar_pair.dart';
import '../widgets/compass_logo.dart';
import '../widgets/hero_panel.dart';
import '../widgets/particle_orbit.dart';
import '../widgets/ripple_rings.dart';
import '../widgets/smoke_ribbons.dart';
import '../widgets/welcome_sheet.dart';

/// Screen 001 — ConfiCircle Welcome / Splash screen.
///
/// Driven deterministically by a single 4000 ms master timeline (`t` in `0..1`)
/// plus three low-cost post-intro loops. When [overrideTimelineT] is provided
/// (by the debug scrubber or golden tests), the scene renders purely at that
/// exact timestamp without advancing internal tickers.
class Screen001Welcome extends ConsumerStatefulWidget {
  const Screen001Welcome({
    super.key,
    this.overrideTimelineT,
    this.overrideGlowPhase = 0.0,
    this.overrideChevronPhase = 0.0,
    this.overrideDriftPhase = 0.0,
    this.showDebugControls = kDebugMode,
  });

  final double? overrideTimelineT;
  final double overrideGlowPhase;
  final double overrideChevronPhase;
  final double overrideDriftPhase;
  final bool showDebugControls;

  @override
  ConsumerState<Screen001Welcome> createState() => _Screen001WelcomeState();
}

class _Screen001WelcomeState extends ConsumerState<Screen001Welcome>
    with TickerProviderStateMixin {
  late final AnimationController _masterController;
  late final AnimationController _glowLoopController;
  late final AnimationController _chevronLoopController;
  late final AnimationController _driftLoopController;
  late final IntroAudioPlayer _audioPlayer;

  bool _startedPlayback = false;

  @override
  void initState() {
    super.initState();
    _masterController = AnimationController(
      vsync: this,
      duration: AppDurations.screen001Intro,
    );
    _glowLoopController = AnimationController(
      vsync: this,
      duration: AppDurations.buttonGlowLoop,
    );
    _chevronLoopController = AnimationController(
      vsync: this,
      duration: AppDurations.chevronPulseLoop,
    );
    _driftLoopController = AnimationController(
      vsync: this,
      duration: AppDurations.ambientDriftLoop,
    );
    _audioPlayer = IntroAudioPlayer();

    if (widget.overrideTimelineT == null) {
      _masterController.addStatusListener(_onMasterStatus);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.overrideTimelineT != null) return;

    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations) {
      _masterController.value = 1.0;
      _glowLoopController.stop();
      _chevronLoopController.stop();
      _driftLoopController.stop();
      return;
    }

    if (!_startedPlayback) {
      _startedPlayback = true;
      precacheImage(
        ResizeImage(const AssetImage(AppAssets.avatarFemale), width: 256),
        context,
      );
      precacheImage(
        ResizeImage(const AssetImage(AppAssets.avatarMale), width: 256),
        context,
      );
      _masterController.forward();
      _audioPlayer.prepareAndPlay();
    }
  }

  void _onMasterStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      _glowLoopController.repeat();
      _chevronLoopController.repeat();
      _driftLoopController.repeat();
    }
  }

  @override
  void dispose() {
    _masterController.removeStatusListener(_onMasterStatus);
    _masterController.dispose();
    _glowLoopController.dispose();
    _chevronLoopController.dispose();
    _driftLoopController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _navigateToNext() {
    if (!mounted) return;
    context.go('/onboarding/screen-002', extra: true);
  }

  @override
  Widget build(BuildContext context) {
    final controllerState = ref.watch(screen001ControllerProvider);
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final effectiveT =
        widget.overrideTimelineT ??
        controllerState.scrubValue ??
        (disableAnimations ? 1.0 : null);

    return Scaffold(
      backgroundColor: AppColors.sheetBackground,
      body: effectiveT != null
          ? _buildScene(
              context: context,
              snapshot: Screen001Snapshot.at(
                effectiveT,
                buttonGlowPhase: widget.overrideGlowPhase,
                chevronPulsePhase: widget.overrideChevronPhase,
                ambientDriftPhase: widget.overrideDriftPhase,
              ),
              lowCostSmoke: controllerState.lowCostSmoke,
            )
          : AnimatedBuilder(
              animation: Listenable.merge([
                _masterController,
                _glowLoopController,
                _chevronLoopController,
                _driftLoopController,
              ]),
              builder: (context, _) {
                final snapshot = Screen001Snapshot.at(
                  _masterController.value,
                  buttonGlowPhase: _glowLoopController.value,
                  chevronPulsePhase: _chevronLoopController.value,
                  ambientDriftPhase: _driftLoopController.value,
                );
                return _buildScene(
                  context: context,
                  snapshot: snapshot,
                  lowCostSmoke: controllerState.lowCostSmoke,
                );
              },
            ),
    );
  }

  Widget _buildScene({
    required BuildContext context,
    required Screen001Snapshot snapshot,
    required bool lowCostSmoke,
  }) {
    final state = ref.read(screen001ControllerProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final heroHeight = h * snapshot.heroHeightRatio;
        final finalSheetHeight = h * (1.0 - AppDimensions.heroFinalHeightRatio);
        final compassDiameter =
            w * AppDimensions.compassDiameterWidthRatio * snapshot.compassScale;
        final compassRadius = compassDiameter * 0.5;
        final compassCenter = Offset(w * 0.5, h * snapshot.compassCenterYRatio);

        Widget scene = Stack(
          fit: StackFit.expand,
          children: [
            // White bottom sheet rising cleanly with the hero shrink.
            Positioned(
              top: heroHeight,
              left: 0,
              right: 0,
              height: finalSheetHeight,
              child: RepaintBoundary(
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: finalSheetHeight,
                  maxHeight: finalSheetHeight,
                  child: WelcomeSheet(
                    eyebrowProgress: snapshot.eyebrowProgress,
                    headlineProgress: snapshot.headlineProgress,
                    bodyProgress: snapshot.bodyProgress,
                    ctaProgress: snapshot.ctaProgress,
                    buttonGlowPhase: snapshot.buttonGlowPhase,
                    chevronPulsePhase: snapshot.chevronPulsePhase,
                    loopIntensity: snapshot.loopIntensity,
                    onGetStarted: _navigateToNext,
                  ),
                ),
              ),
            ),

            // Top navy hero panel with compass, smoke, ripples, particles, avatars.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: heroHeight,
              child: HeroPanel(
                height: heroHeight,
                bottomCornerRadius: snapshot.heroCornerRadius,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    RippleRingsLayer(
                      compassCenter: compassCenter,
                      compassRadius: compassRadius,
                      rippleProgress: snapshot.rippleProgress,
                      coralArcOpacity: snapshot.coralArcOpacity,
                      ambientDriftPhase: snapshot.ambientDriftPhase,
                    ),
                    SmokeRibbonsLayer(
                      compassCenter: compassCenter,
                      compassRadius: compassRadius,
                      ribbonProgress: snapshot.ribbonProgress,
                      ribbonMorph: snapshot.ribbonMorph,
                      ambientSmokeOpacity: snapshot.ambientSmokeOpacity,
                      ambientDriftPhase: snapshot.ambientDriftPhase,
                      lowCostFallback: lowCostSmoke,
                    ),
                    ParticleOrbitLayer(
                      compassCenter: compassCenter,
                      compassRadius: compassRadius,
                      opacity: snapshot.particleOpacity,
                      ambientDriftPhase: snapshot.ambientDriftPhase,
                    ),
                    AvatarPair(
                      screenWidth: w,
                      compassCenterY: compassCenter.dy,
                      progress: snapshot.avatarsProgress,
                    ),
                    Positioned(
                      left: compassCenter.dx - compassRadius,
                      top: compassCenter.dy - compassRadius,
                      child: CompassLogo(
                        diameter: compassDiameter,
                        neumorphicScale: snapshot.neumorphicScale,
                        neumorphicOpacity: snapshot.neumorphicOpacity,
                        ringOpacity: snapshot.ringOpacity,
                        ringGrowth: snapshot.ringGrowth,
                        ringBreathScale: snapshot.ringBreathScale,
                        compassFaceOpacity: snapshot.compassFaceOpacity,
                        needleFaintOpacity: snapshot.needleFaintOpacity,
                        needleColorProgress: snapshot.needleColorProgress,
                        needleAngleDeltaRad: snapshot.needleAngleDeltaRad,
                        needleSheen: snapshot.needleSheen,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Debug-only controls (never rendered in release or golden tests).
            if (widget.showDebugControls && widget.overrideTimelineT == null)
              Positioned(
                top: 0,
                right: 12,
                child: SafeArea(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: state.isMuted ? 'Unmute cue' : 'Mute cue',
                        onPressed: () {
                          final nextMuted = !state.isMuted;
                          ref
                              .read(screen001ControllerProvider.notifier)
                              .setMuted(nextMuted);
                          _audioPlayer.setMuted(nextMuted);
                        },
                        icon: Icon(
                          state.isMuted
                              ? Icons.volume_off_rounded
                              : Icons.volume_up_rounded,
                          color: AppColors.white.withValues(alpha: 0.72),
                          size: 20,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Open timeline scrubber',
                        onPressed: () => context.push('/debug/scrubber'),
                        icon: Icon(
                          Icons.tune_rounded,
                          color: AppColors.white.withValues(alpha: 0.72),
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );

        if (snapshot.screenScale < 0.999) {
          scene = Transform.scale(scale: snapshot.screenScale, child: scene);
        }
        if (snapshot.screenOpacity < 0.999) {
          scene = Opacity(opacity: snapshot.screenOpacity, child: scene);
        }
        return scene;
      },
    );
  }
}
