import 'package:material_ui/material_ui.dart';

import '../theme/tour_tokens.dart';

/// Frames mobile-first `390 x 844` onboarding and destination screens in a
/// centred rounded device container on desktop viewports while passing through
/// edge-to-edge on compact mobile viewports (`<= 430 px`).
class PhoneViewportShell extends StatelessWidget {
  const PhoneViewportShell({super.key, required this.child});

  final Widget child;

  static const double _mobileBreakpoint = 430.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= _mobileBreakpoint) {
          return child;
        }

        return Scaffold(
          backgroundColor: TourColors.offWhite,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 390,
                  maxHeight: 844,
                ),
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: TourColors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: TourColors.inkNavy.withValues(alpha: 0.08),
                        blurRadius: 28,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    removeBottom: true,
                    removeLeft: true,
                    removeRight: true,
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
