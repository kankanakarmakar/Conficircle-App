import 'package:conficircle/app/app.dart';
import 'package:conficircle/features/explore/presentation/screen_010_explore_home.dart';
import 'package:conficircle/features/explore/presentation/screen_011_problem_intro.dart';
import 'package:conficircle/features/onboarding/home_placeholder/presentation/home_placeholder_screen.dart';
import 'package:conficircle/features/onboarding/intake/presentation/screen_007_brings_you.dart';
import 'package:conficircle/features/onboarding/intake/presentation/screen_008_explore.dart';
import 'package:conficircle/features/onboarding/intake/presentation/screen_009_all_interests.dart';
import 'package:conficircle/features/onboarding/quick_tour/audio/tour_audio_service.dart';
import 'package:conficircle/features/onboarding/quick_tour/widgets/tour_shell.dart';
import 'package:conficircle/features/onboarding/screen_001_welcome/animation/screen_001_timeline.dart';
import 'package:conficircle/features/onboarding/screen_001_welcome/presentation/screen_001_welcome.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _SpyTourAudioService extends TourAudioService {
  int forwardCount = 0;
  int arrivalCount = 0;
  int stopCount = 0;

  @override
  Future<void> playForwardTone() async {
    forwardCount++;
  }

  @override
  Future<void> playArrivalCueOnce() async {
    arrivalCount++;
  }

  @override
  Future<void> stopAllImmediate() async {
    stopCount++;
  }
}

void main() {
  test('Screen001Snapshot.at is purely deterministic', () {
    final a = Screen001Snapshot.at(0.625);
    final b = Screen001Snapshot.at(0.625);
    expect(a.heroHeightRatio, b.heroHeightRatio);
    expect(a.compassCenterYRatio, b.compassCenterYRatio);
    expect(a.needleAngleDeltaRad, b.needleAngleDeltaRad);
    expect(a.avatarsProgress, b.avatarsProgress);
  });

  testWidgets('disableAnimations jumps straight to final Screen 001 state', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Screen001Welcome(showDebugControls: false),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('WELCOME'), findsNothing);
    expect(find.text('Welcome to\nConfiCircle.'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('Get Started navigates to Quick Tour Screen 002', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: ConfiCircleApp()));
    await tester.pump(const Duration(milliseconds: 7400));
    await tester.pump();

    await tester.tap(find.text('Get Started'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(TourShell), findsOneWidget);
    expect(find.text('QUICK TOUR · 1 OF 4'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pump(const Duration(milliseconds: 260));
    expect(find.text('YOU ARE ALL SET'), findsOneWidget);

    await tester.tap(find.text('Start Exploring'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(Screen007BringsYou), findsOneWidget);
    expect(find.text('What brings\nyou to\nConfiCircle?'), findsOneWidget);

    await tester.tap(find.text("I'm just exploring."));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Next'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byType(Screen008Explore), findsOneWidget);

    await tester.tap(find.text('Grow in my career'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Explore more options'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(Screen009AllInterests), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'imposter');
    await tester.pump();
    expect(find.text('Overcome imposter feelings'), findsOneWidget);
    await tester.tap(find.text('Overcome imposter feelings'));
    await tester.pump(const Duration(milliseconds: 150));

    await tester.tap(find.text('Apply selections'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(Screen008Explore), findsOneWidget);
    expect(find.text('Overcome imposter feelings'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(Screen010ExploreHome), findsOneWidget);

    await tester.tap(
      find.text(
        'I would like more clarity on how to choose the right job and career for myself.',
      ),
    );
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(Screen011ProblemIntro), findsOneWidget);
  });

  testWidgets('Quick Tour full Next flow plays arrival cue only on 006', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final spyAudio = _SpyTourAudioService();
    final router = GoRouter(
      initialLocation: '/tour',
      routes: [
        GoRoute(
          path: '/tour',
          builder: (_, _) => TourShell(audioService: spyAudio),
        ),
        GoRoute(
          path: '/onboarding/screen-007',
          builder: (_, _) => const Screen007BringsYou(),
        ),
        GoRoute(
          path: '/home',
          builder: (_, _) => const HomePlaceholderScreen(),
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pump();

    expect(find.text('QUICK TOUR · 1 OF 4'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    // Tap the visible Next pill button (002 -> 003)
    await tester.tap(find.text('Next'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('QUICK TOUR · 2 OF 4'), findsOneWidget);

    for (var step = 3; step <= 4; step++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('QUICK TOUR · $step OF 4'), findsOneWidget);
    }

    expect(spyAudio.forwardCount, 3);
    expect(spyAudio.arrivalCount, 0);

    // Final Next (005 -> 006): plays only arrival cue, not forward tone.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump(const Duration(milliseconds: 320));
    expect(find.text('YOU ARE ALL SET'), findsOneWidget);
    expect(find.text('Start exploring.'), findsOneWidget);
    expect(spyAudio.forwardCount, 3);
    expect(spyAudio.arrivalCount, 1);

    await tester.tap(find.text('Start Exploring'));
    await tester.pump();
    expect(find.byType(Screen007BringsYou), findsOneWidget);
  });

  testWidgets('Skip jumps to Screen 006 and plays arrival cue once', (
    tester,
  ) async {
    final spyAudio = _SpyTourAudioService();
    await tester.pumpWidget(
      MaterialApp(home: TourShell(initialPage: 1, audioService: spyAudio)),
    );
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('YOU ARE ALL SET'), findsOneWidget);
    expect(spyAudio.forwardCount, 0);
    expect(spyAudio.arrivalCount, 1);
  });

  testWidgets(
    'Swipe left advances and rapid Skip mid-transition lands on 006',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final spyAudio = _SpyTourAudioService();
      await tester.pumpWidget(
        MaterialApp(home: TourShell(audioService: spyAudio)),
      );
      await tester.pump();

      // Swipe left on hero to advance 002 -> 003
      await tester.fling(find.byType(TourShell), const Offset(-220, 0), 900);
      await tester.pump(const Duration(milliseconds: 80));
      // Rapidly trigger Skip mid-transition
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump(const Duration(milliseconds: 260));

      expect(find.text('YOU ARE ALL SET'), findsOneWidget);
      expect(spyAudio.arrivalCount, 1);
    },
  );
}
