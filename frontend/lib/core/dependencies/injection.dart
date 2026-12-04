import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../network/dio_client.dart';
import '../theme/theme_cubit.dart';

import 'package:crypto_research_app/feature/market/data/datasource/market_remote_datasource.dart';
import 'package:crypto_research_app/feature/market/data/repository/market_repository_impl.dart';
import 'package:crypto_research_app/feature/market/domain/repository/market_repository.dart';
import 'package:crypto_research_app/feature/market/domain/usecase/get_coins_usecase.dart';
import 'package:crypto_research_app/feature/market/presentation/bloc/coin_list_bloc.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  await Hive.initFlutter();
  final settingsBox = await Hive.openBox('settings');

  getIt.registerLazySingleton<DioClient>(() => DioClient());
  getIt.registerSingleton<ThemeCubit>(ThemeCubit(settingsBox));
  // market feature
  getIt.registerLazySingleton<MarketRemoteDataSource>(
    () => MarketRemoteDataSourceImpl(getIt<DioClient>().dio),
  );
  getIt.registerLazySingleton<MarketRepository>(
    () => MarketRepositoryImpl(getIt<MarketRemoteDataSource>()),
  );
  getIt.registerLazySingleton<GetCoinsUseCase>(
    () => GetCoinsUseCase(getIt<MarketRepository>()),
  );
  getIt.registerFactory<CoinListBloc>(
    () => CoinListBloc(getIt<GetCoinsUseCase>()),
  );
}
