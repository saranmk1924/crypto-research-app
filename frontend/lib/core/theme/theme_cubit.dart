// lib/core/theme/theme_cubit.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';

/// Holds the current ThemeMode and saves it in Hive so the choice is
/// remembered between app launches. Shared app-wide through GetIt.
class ThemeCubit extends Cubit<ThemeMode> {
  // Start with whatever was saved last time.
  ThemeCubit(this._box) : super(_read(_box));

  final Box _box;
  static const _key = 'themeMode';

  /// Reads the saved mode (stored as an enum index). Defaults to "system"
  /// on first launch.
  static ThemeMode _read(Box box) {
    final index = box.get(_key, defaultValue: ThemeMode.system.index) as int;
    return ThemeMode.values[index];
  }

  /// Switches between dark and light, saves the choice, and notifies the UI.
  void setDark(bool isDark) {
    final mode = isDark ? ThemeMode.dark : ThemeMode.light;
    _box.put(_key, mode.index);
    emit(mode);
  }
}