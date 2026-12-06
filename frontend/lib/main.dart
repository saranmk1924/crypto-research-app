// lib/main.dart
import 'package:crypto_research_app/core/router/app_router.dart';
import 'package:crypto_research_app/feature/watchlist/presentation/bloc/watchlist_cubit.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/dependencies/injection.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';

/// App entry point.
/// Initializes Flutter bindings, registers all dependencies (GetIt, Hive, etc.),
/// and only then launches the UI.
Future<void> main() async {
  // Required before any async work or plugin use that runs before runApp().
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Sets up GetIt: Dio client, data sources, repositories, use cases and the
  // app-wide cubits. Must finish before the widgets ask for them.
  await setupDependencies();
  runApp(const CryptoApp());
}

/// Root widget of the app.
/// Provides the two app-wide cubits (theme and watchlist) to the whole widget
/// tree and wires up the router and light/dark themes.
class CryptoApp extends StatelessWidget {
  const CryptoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // BlocProvider.value reuses the singleton instances from GetIt instead of
        // creating new ones. This is what lets every screen share the same
        // theme and watchlist state (e.g. the star icon is always in sync).
        BlocProvider.value(value: getIt<ThemeCubit>()),
        BlocProvider.value(value: getIt<WatchlistCubit>()),
      ],
      // Rebuilds the MaterialApp whenever the user switches the theme.
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, mode) {
          return MaterialApp.router(
            title: 'Crypto Research',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            // light / dark / system, driven by ThemeCubit and saved in Hive.
            themeMode: mode,
            // GoRouter config: bottom-tab shell + coin detail route.
            routerConfig: appRouter,
          );
        },
      ),
    );
  }
}
