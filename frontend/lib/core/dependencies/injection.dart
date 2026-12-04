import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../network/dio_client.dart';
import '../theme/theme_cubit.dart';

import 'package:crypto_research_app/feature/market/data/datasource/market_remote_datasource.dart';
import 'package:crypto_research_app/feature/market/data/repository/market_repository_impl.dart';
import 'package:crypto_research_app/feature/market/domain/repository/market_repository.dart';
import 'package:crypto_research_app/feature/market/domain/usecase/get_coins_usecase.dart';
import 'package:crypto_research_app/feature/market/presentation/bloc/coin_list_bloc.dart';
import 'package:crypto_research_app/feature/coin_detail/data/datasource/coin_detail_remote_datasource.dart';
import 'package:crypto_research_app/feature/coin_detail/data/repository/coin_detail_repository_impl.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/repository/coin_detail_repository.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/usecase/get_coin_chart_usecase.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/usecase/get_coin_detail_usecase.dart';
import 'package:crypto_research_app/feature/coin_detail/presentation/bloc/coin_detail_bloc.dart';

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
  // coin detail feature
  getIt.registerLazySingleton<CoinDetailRemoteDataSource>(
    () => CoinDetailRemoteDataSourceImpl(getIt<DioClient>().dio),
  );
  getIt.registerLazySingleton<CoinDetailRepository>(
    () => CoinDetailRepositoryImpl(getIt<CoinDetailRemoteDataSource>()),
  );
  getIt.registerLazySingleton<GetCoinDetailUseCase>(
    () => GetCoinDetailUseCase(getIt<CoinDetailRepository>()),
  );
  getIt.registerLazySingleton<GetCoinChartUseCase>(
    () => GetCoinChartUseCase(getIt<CoinDetailRepository>()),
  );
  getIt.registerFactoryParam<CoinDetailBloc, String, void>(
    (coinId, _) => CoinDetailBloc(
      getIt<GetCoinDetailUseCase>(),
      getIt<GetCoinChartUseCase>(),
      coinId: coinId,
    ),
  );
}
