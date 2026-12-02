import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../network/dio_client.dart';
import '../theme/theme_cubit.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  await Hive.initFlutter();
  final settingsBox = await Hive.openBox('settings');

  getIt.registerLazySingleton<DioClient>(() => DioClient());
  getIt.registerSingleton<ThemeCubit>(ThemeCubit(settingsBox));
}