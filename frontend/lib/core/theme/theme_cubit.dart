import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._box) : super(_read(_box));

  final Box _box;
  static const _key = 'themeMode';

  static ThemeMode _read(Box box) {
    final index = box.get(_key, defaultValue: ThemeMode.system.index) as int;
    return ThemeMode.values[index];
  }

  void setDark(bool isDark) {
    final mode = isDark ? ThemeMode.dark : ThemeMode.light;
    _box.put(_key, mode.index);
    emit(mode);
  }
}