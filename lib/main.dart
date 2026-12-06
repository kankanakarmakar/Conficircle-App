import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'features/onboarding/screen_001_welcome/widgets/smoke_ribbons.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // Preload optional GLSL smoke shader before first frame (falls back gracefully).
  await SmokeShaderCache.preload();
  runApp(const ProviderScope(child: ConfiCircleApp()));
}
