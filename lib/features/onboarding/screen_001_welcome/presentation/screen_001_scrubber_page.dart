import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../controller/screen_001_controller.dart';
import 'screen_001_welcome.dart';

/// Debug-only timeline scrubber (`0.00 s` – `4.00 s`, 96 frames @ 24 fps)
/// for side-by-side frame comparison against `docs/reference_frames/`.
class Screen001ScrubberPage extends ConsumerStatefulWidget {
  const Screen001ScrubberPage({super.key});

  @override
  ConsumerState<Screen001ScrubberPage> createState() =>
      _Screen001ScrubberPageState();
}

class _Screen001ScrubberPageState extends ConsumerState<Screen001ScrubberPage> {
  static const int _totalFrames = 96;
  static const List<double> _presetsSec = [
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

  double _t = 1.0;

  int get _frameNumber => ((_t * (_totalFrames - 1)).round() + 1).clamp(1, 96);

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(screen001ControllerProvider);
    final sec = _t * 4.0;

    return Scaffold(
      backgroundColor: AppColors.navyDeep,
      appBar: AppBar(
        backgroundColor: AppColors.navyDeep,
        foregroundColor: AppColors.white,
        title: Text(
          'Screen 001 Scrubber — ${sec.toStringAsFixed(2)}s (f_${_frameNumber.toString().padLeft(3, '0')})',
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          Row(
            children: [
              const Text('Fallback', style: TextStyle(fontSize: 12)),
              Switch(
                value: state.lowCostSmoke,
                onChanged: (v) => ref
                    .read(screen001ControllerProvider.notifier)
                    .setLowCostSmoke(v),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 523 / 1091,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Screen001Welcome(
                    overrideTimelineT: _t,
                    showDebugControls: false,
                  ),
                ),
              ),
            ),
          ),
          Container(
            color: const Color(0xFF0E172E),
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          final prev = (_frameNumber - 2).clamp(0, 95);
                          setState(() => _t = prev / 95.0);
                        },
                        icon: const Icon(
                          Icons.skip_previous,
                          color: AppColors.white,
                        ),
                      ),
                      Expanded(
                        child: Slider(
                          value: _t,
                          min: 0.0,
                          max: 1.0,
                          onChanged: (v) => setState(() => _t = v),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          final next = (_frameNumber).clamp(0, 95);
                          setState(() => _t = next / 95.0);
                        },
                        icon: const Icon(
                          Icons.skip_next,
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: _presetsSec.map((s) {
                      return ActionChip(
                        label: Text('${s.toStringAsFixed(1)}s'),
                        onPressed: () => setState(() => _t = s / 4.0),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
