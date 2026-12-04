import 'package:crypto_research_app/feature/watchlist/data/datasource/watchlist_local_datasource.dart';
import 'package:crypto_research_app/feature/watchlist/data/repository/watchlist_repository_impl.dart';
import 'package:crypto_research_app/feature/watchlist/domain/repository/watchlist_repository.dart';
import 'package:crypto_research_app/feature/watchlist/domain/usecase/get_watchlist_ids_usecase.dart';
import 'package:crypto_research_app/feature/watchlist/domain/usecase/toggle_watchlist_usecase.dart';
import 'package:crypto_research_app/feature/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:crypto_research_app/feature/watchlist/presentation/bloc/watchlist_cubit.dart';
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
import 'package:crypto_research_app/feature/market_stats/data/datasource/market_stats_remote_datasource.dart';
import 'package:crypto_research_app/feature/market_stats/data/repository/market_stats_repository_impl.dart';
import 'package:crypto_research_app/feature/market_stats/domain/repository/market_stats_repository.dart';
import 'package:crypto_research_app/feature/market_stats/domain/usecase/get_global_stats_usecase.dart';
import 'package:crypto_research_app/feature/market_stats/domain/usecase/get_market_movers_usecase.dart';
import 'package:crypto_research_app/feature/market_stats/domain/usecase/get_trending_coins_usecase.dart';
import 'package:crypto_research_app/feature/market_stats/presentation/bloc/market_stats_bloc.dart';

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
  // watchlist feature
  final watchlistBox = await Hive.openBox('watchlist');
  getIt.registerLazySingleton<WatchlistLocalDataSource>(
    () => WatchlistLocalDataSourceImpl(watchlistBox),
  );
  getIt.registerLazySingleton<WatchlistRepository>(
    () => WatchlistRepositoryImpl(getIt<WatchlistLocalDataSource>()),
  );
  getIt.registerLazySingleton<GetWatchlistIdsUseCase>(
    () => GetWatchlistIdsUseCase(getIt<WatchlistRepository>()),
  );
  getIt.registerLazySingleton<ToggleWatchlistUseCase>(
    () => ToggleWatchlistUseCase(getIt<WatchlistRepository>()),
  );
  getIt.registerSingleton<WatchlistCubit>(
    WatchlistCubit(
      getIt<GetWatchlistIdsUseCase>(),
      getIt<ToggleWatchlistUseCase>(),
    ),
  );
  getIt.registerFactory<WatchlistBloc>(
    () => WatchlistBloc(getIt<GetCoinsUseCase>()),
  );
  // market stats feature
  getIt.registerLazySingleton<MarketStatsRemoteDataSource>(
    () => MarketStatsRemoteDataSourceImpl(getIt<DioClient>().dio),
  );
  getIt.registerLazySingleton<MarketStatsRepository>(
    () => MarketStatsRepositoryImpl(getIt<MarketStatsRemoteDataSource>()),
  );
  getIt.registerLazySingleton<GetGlobalStatsUseCase>(
    () => GetGlobalStatsUseCase(getIt<MarketStatsRepository>()),
  );
  getIt.registerLazySingleton<GetTrendingCoinsUseCase>(
    () => GetTrendingCoinsUseCase(getIt<MarketStatsRepository>()),
  );
  getIt.registerLazySingleton<GetMarketMoversUseCase>(
    () => GetMarketMoversUseCase(getIt<GetCoinsUseCase>()),
  );
  getIt.registerFactory<MarketStatsBloc>(
    () => MarketStatsBloc(
      getIt<GetGlobalStatsUseCase>(),
      getIt<GetTrendingCoinsUseCase>(),
      getIt<GetMarketMoversUseCase>(),
    ),
  );
}
