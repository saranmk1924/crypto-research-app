// lib/core/dependencies/injection.dart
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

/// Global GetIt service locator. Use `getIt<Type>()` anywhere to get a
/// registered dependency.
final getIt = GetIt.instance;

/// Registers every dependency of the app. Called once from `main()` before
/// `runApp`.
///
/// Registration types used here:
///  - registerSingleton     : created immediately, one shared instance.
///  - registerLazySingleton : created on first use, then one shared instance.
///  - registerFactory       : a NEW instance on every request (used for blocs
///                            that belong to a single screen).
///
/// Each feature is wired bottom-up following the data flow:
///   DataSource -> Repository -> UseCase(s) -> Bloc
Future<void> setupDependencies() async {
  // Hive local storage. 'settings' box holds user preferences (theme).
  await Hive.initFlutter();
  final settingsBox = await Hive.openBox('settings');

  // One shared Dio HTTP client (base URL comes from AppConfig).
  getIt.registerLazySingleton<DioClient>(() => DioClient());

  // App-wide theme state; singleton so every screen's toggle stays in sync.
  getIt.registerSingleton<ThemeCubit>(ThemeCubit(settingsBox));

  // ---------- market feature (coin list) ----------
  getIt.registerLazySingleton<MarketRemoteDataSource>(
    () => MarketRemoteDataSourceImpl(getIt<DioClient>().dio),
  );
  getIt.registerLazySingleton<MarketRepository>(
    () => MarketRepositoryImpl(getIt<MarketRemoteDataSource>()),
  );
  getIt.registerLazySingleton<GetCoinsUseCase>(
    () => GetCoinsUseCase(getIt<MarketRepository>()),
  );
  // Factory: each Markets screen gets a fresh bloc with its own list state.
  getIt.registerFactory<CoinListBloc>(
    () => CoinListBloc(getIt<GetCoinsUseCase>()),
  );

  // ---------- coin detail feature ----------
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
  // Factory with a parameter: the bloc needs the coin id of the opened screen,
  // so call it as `getIt<CoinDetailBloc>(param1: coinId)`.
  getIt.registerFactoryParam<CoinDetailBloc, String, void>(
    (coinId, _) => CoinDetailBloc(
      getIt<GetCoinDetailUseCase>(),
      getIt<GetCoinChartUseCase>(),
      coinId: coinId,
    ),
  );

  // ---------- watchlist feature ----------
  // Separate Hive box that stores the saved coin ids.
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
  // Singleton: the star icon on every screen reads this one shared state.
  getIt.registerSingleton<WatchlistCubit>(
    WatchlistCubit(
      getIt<GetWatchlistIdsUseCase>(),
      getIt<ToggleWatchlistUseCase>(),
    ),
  );
  // Bloc for the Watchlist tab. Reuses GetCoinsUseCase (the /coins?ids= route).
  getIt.registerFactory<WatchlistBloc>(
    () => WatchlistBloc(getIt<GetCoinsUseCase>()),
  );

  // ---------- market stats feature ----------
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
  // Top gainers/losers are built from the coin list, so this use case depends
  // on GetCoinsUseCase instead of the stats repository.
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