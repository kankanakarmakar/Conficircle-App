import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Placeholder stub for future Screen 002.
class Screen002Placeholder extends StatelessWidget {
  const Screen002Placeholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightSurface,
      appBar: AppBar(backgroundColor: AppColors.lightSurface, elevation: 0),
      body: const SafeArea(child: SizedBox.expand()),
    );
  }
}
