// lib/core/common_widget/theme_toggle_button.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:crypto_research_app/core/theme/theme_cubit.dart';

/// App bar icon button that switches between light and dark mode.
/// Placed in every screen's app bar; the choice is saved by ThemeCubit.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    // Reads the theme currently on screen to decide which icon to show.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
      icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
      // Flip to the opposite mode.
      onPressed: () => context.read<ThemeCubit>().setDark(!isDark),
    );
  }
}