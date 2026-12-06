import 'package:conficircle/core/constants/assets.dart';
import 'package:conficircle/core/theme/app_theme.dart';
import 'package:conficircle/features/onboarding/screen_001_welcome/presentation/screen_001_welcome.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const List<double> _goldenSeconds = [
  0.0,
  0.5,
  1.0,
  1.5,
  2.0,
  2.5,
  3.0,
  3.5,
  4.0,
];

void main() {
  for (final sec in _goldenSeconds) {
    final label = sec.toStringAsFixed(1).replaceAll('.', '_');
    testWidgets('Screen001 golden at t=${sec.toStringAsFixed(1)}s', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final t = sec / 4.0;
      late BuildContext capturedContext;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            home: Builder(
              builder: (context) {
                capturedContext = context;
                return Screen001Welcome(
                  overrideTimelineT: t,
                  showDebugControls: false,
                );
              },
            ),
          ),
        ),
      );

      // Ensure 4K avatar PNGs are decoded before golden capture.
      await tester.runAsync(() async {
        await precacheImage(
          const AssetImage(AppAssets.avatarFemale),
          capturedContext,
        );
        await precacheImage(
          const AssetImage(AppAssets.avatarMale),
          capturedContext,
        );
      });
      await tester.pump();

      await expectLater(
        find.byType(Screen001Welcome),
        matchesGoldenFile('goldens/screen_001_t_$label.png'),
      );
    });
  }
}
