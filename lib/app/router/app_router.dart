import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/durations.dart';
import '../../core/widgets/phone_viewport_shell.dart';
import '../../features/explore/data/walkthrough_content.dart';
import '../../features/explore/presentation/screen_010_explore_home.dart';
import '../../features/explore/presentation/screen_032_036_resource_detail.dart';
import '../../features/explore/presentation/screen_011_problem_intro.dart';
import '../../features/explore/presentation/screen_017_tool_detail.dart';
import '../../features/explore/presentation/screen_018_video_detail.dart';
import '../../features/explore/presentation/screen_022_contribute.dart';
import '../../features/explore/presentation/screen_024_login_prompt.dart';
import '../../features/explore/presentation/walkthrough_step_screen.dart';
import '../../features/onboarding/home_placeholder/presentation/home_placeholder_screen.dart';
import '../../features/onboarding/intake/presentation/screen_007_brings_you.dart';
import '../../features/onboarding/intake/presentation/screen_008_explore.dart';
import '../../features/onboarding/intake/presentation/screen_009_all_interests.dart';
import '../../features/onboarding/quick_tour/widgets/tour_shell.dart';
import '../../features/onboarding/screen_001_welcome/controller/screen_001_controller.dart';
import '../../features/onboarding/screen_001_welcome/presentation/screen_001_scrubber_page.dart';
import '../../features/onboarding/screen_001_welcome/presentation/screen_001_welcome.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/onboarding/screen-001',
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/onboarding/screen-001'),
      ShellRoute(
        builder: (context, state, child) => PhoneViewportShell(child: child),
        routes: [
          GoRoute(
            path: '/onboarding/screen-001',
            name: 'screen001',
            pageBuilder: (context, state) => _slideTransitionPage(
              key: state.pageKey,
              child: const Screen001Welcome(),
            ),
          ),
          GoRoute(
            path: '/onboarding/screen-002',
            name: 'screen002',
            pageBuilder: (context, state) {
              final muted = ref.read(screen001ControllerProvider).isMuted;
              final playEntranceTone = state.extra == true;
              return _slideTransitionPage(
                key: state.pageKey,
                child: TourShell(
                  initialPage: 0,
                  initialMuted: muted,
                  playEntranceTone: playEntranceTone,
                ),
              );
            },
          ),
          GoRoute(
            path: '/onboarding/screen-003',
            name: 'screen003',
            pageBuilder: (context, state) => _slideTransitionPage(
              key: state.pageKey,
              child: const TourShell(initialPage: 1),
            ),
          ),
          GoRoute(
            path: '/onboarding/screen-004',
            name: 'screen004',
            pageBuilder: (context, state) => _slideTransitionPage(
              key: state.pageKey,
              child: const TourShell(initialPage: 2),
            ),
          ),
          GoRoute(
            path: '/onboarding/screen-005',
            name: 'screen005',
            pageBuilder: (context, state) => _slideTransitionPage(
              key: state.pageKey,
              child: const TourShell(initialPage: 3),
            ),
          ),
          GoRoute(
            path: '/onboarding/screen-006',
            name: 'screen006',
            pageBuilder: (context, state) => _slideTransitionPage(
              key: state.pageKey,
              child: const TourShell(initialPage: 4),
            ),
          ),
          GoRoute(
            path: '/onboarding/screen-007',
            name: 'screen007',
            pageBuilder: (context, state) => _slideTransitionPage(
              key: state.pageKey,
              child: const Screen007BringsYou(),
            ),
          ),
          GoRoute(
            path: '/onboarding/screen-008',
            name: 'screen008',
            pageBuilder: (context, state) => _slideTransitionPage(
              key: state.pageKey,
              child: const Screen008Explore(),
            ),
          ),
          GoRoute(
            path: '/onboarding/screen-009',
            name: 'screen009',
            pageBuilder: (context, state) => _slideTransitionPage(
              key: state.pageKey,
              child: const Screen009AllInterests(),
            ),
          ),
          GoRoute(
            path: '/onboarding/screen-010',
            name: 'screen010',
            pageBuilder: (context, state) => _slideTransitionPage(
              key: state.pageKey,
              child: const Screen010ExploreHome(),
            ),
          ),
          GoRoute(
            path: '/onboarding/screen-011/:problemId',
            name: 'screen011',
            pageBuilder: (context, state) {
              final id =
                  state.pathParameters['problemId'] ?? 'l4_career_clarity';
              return _slideTransitionPage(
                key: state.pageKey,
                child: Screen011ProblemIntro(problemId: id),
              );
            },
          ),
          GoRoute(
            path: '/onboarding/walkthrough/:problemId/:step',
            name: 'walkthroughStep',
            pageBuilder: (context, state) {
              final id =
                  state.pathParameters['problemId'] ?? 'l4_career_clarity';
              final step =
                  int.tryParse(state.pathParameters['step'] ?? '12') ?? 12;
              return _slideTransitionPage(
                key: state.pageKey,
                child: WalkthroughStepScreen(problemId: id, stepNumber: step),
              );
            },
          ),
          GoRoute(
            path: '/onboarding/screen-017/:problemId/:toolId',
            name: 'screen017',
            pageBuilder: (context, state) {
              final pid =
                  state.pathParameters['problemId'] ?? 'l4_career_clarity';
              final tid =
                  state.pathParameters['toolId'] ?? 'tool_headline_builder';
              return _slideTransitionPage(
                key: state.pageKey,
                child: Screen017ToolDetail(problemId: pid, toolId: tid),
              );
            },
          ),
          GoRoute(
            path: '/onboarding/screen-018/:problemId/:videoId',
            name: 'screen018',
            pageBuilder: (context, state) {
              final pid =
                  state.pathParameters['problemId'] ?? 'l4_career_clarity';
              final vid =
                  state.pathParameters['videoId'] ?? 'vid_standup_formula';
              return _slideTransitionPage(
                key: state.pageKey,
                child: Screen018VideoDetail(problemId: pid, videoId: vid),
              );
            },
          ),
          GoRoute(
            path: '/onboarding/screen-032/:problemId/:resourceId',
            name: 'screen032',
            pageBuilder: (context, state) => _slideTransitionPage(
              key: state.pageKey,
              child: ScreenResourceDetail(
                problemId:
                    state.pathParameters['problemId'] ?? 'l4_career_clarity',
                resourceId: state.pathParameters['resourceId'] ?? '',
                expectedType: ExploreResourceType.article,
              ),
            ),
          ),
          GoRoute(
            path: '/onboarding/screen-033/:problemId/:resourceId',
            name: 'screen033',
            pageBuilder: (context, state) => _slideTransitionPage(
              key: state.pageKey,
              child: ScreenResourceDetail(
                problemId:
                    state.pathParameters['problemId'] ?? 'l4_career_clarity',
                resourceId: state.pathParameters['resourceId'] ?? '',
                expectedType: ExploreResourceType.quote,
              ),
            ),
          ),
          GoRoute(
            path: '/onboarding/screen-034/:problemId/:resourceId',
            name: 'screen034',
            pageBuilder: (context, state) => _slideTransitionPage(
              key: state.pageKey,
              child: ScreenResourceDetail(
                problemId:
                    state.pathParameters['problemId'] ?? 'l4_career_clarity',
                resourceId: state.pathParameters['resourceId'] ?? '',
                expectedType: ExploreResourceType.doYouKnow,
              ),
            ),
          ),
          GoRoute(
            path: '/onboarding/screen-035/:problemId/:resourceId',
            name: 'screen035',
            pageBuilder: (context, state) => _slideTransitionPage(
              key: state.pageKey,
              child: ScreenResourceDetail(
                problemId:
                    state.pathParameters['problemId'] ?? 'l4_career_clarity',
                resourceId: state.pathParameters['resourceId'] ?? '',
                expectedType: ExploreResourceType.practicalAdvice,
              ),
            ),
          ),
          GoRoute(
            path: '/onboarding/screen-036/:problemId/:resourceId',
            name: 'screen036',
            pageBuilder: (context, state) => _slideTransitionPage(
              key: state.pageKey,
              child: ScreenResourceDetail(
                problemId:
                    state.pathParameters['problemId'] ?? 'l4_career_clarity',
                resourceId: state.pathParameters['resourceId'] ?? '',
                expectedType: ExploreResourceType.story,
              ),
            ),
          ),
          GoRoute(
            path: '/onboarding/screen-022/:problemId',
            name: 'screen022',
            pageBuilder: (context, state) {
              final id =
                  state.pathParameters['problemId'] ?? 'l4_career_clarity';
              return _slideTransitionPage(
                key: state.pageKey,
                child: Screen022Contribute(problemId: id),
              );
            },
          ),
          GoRoute(
            path: '/onboarding/screen-024',
            name: 'screen024',
            pageBuilder: (context, state) => _fadePage(
              key: state.pageKey,
              child: const Screen024LoginPrompt(),
            ),
          ),
          GoRoute(
            path: '/home',
            name: 'home',
            pageBuilder: (context, state) => _fadePage(
              key: state.pageKey,
              child: const HomePlaceholderScreen(),
            ),
          ),
          if (kDebugMode)
            GoRoute(
              path: '/debug/scrubber',
              name: 'debugScrubber',
              builder: (context, state) => const Screen001ScrubberPage(),
            ),
        ],
      ),
    ],
  );
});

CustomTransitionPage<void> _slideTransitionPage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final reducedMotion =
          MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (reducedMotion) {
        return FadeTransition(opacity: animation, child: child);
      }

      const curve = Cubic(0.22, 1.0, 0.36, 1.0);
      final inCurved = CurvedAnimation(parent: animation, curve: curve);
      final outCurved = CurvedAnimation(
        parent: secondaryAnimation,
        curve: curve,
      );

      return SlideTransition(
        position: Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-0.24, 0.0),
        ).animate(outCurved),
        child: FadeTransition(
          opacity: Tween<double>(begin: 1.0, end: 0.6).animate(outCurved),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(inCurved),
            child: child,
          ),
        ),
      );
    },
  );
}

CustomTransitionPage<void> _fadePage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    transitionDuration: AppDurations.routeTransition,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(opacity: curved, child: child);
    },
  );
}
