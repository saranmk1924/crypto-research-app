import 'package:crypto_research_app/core/failure/app_failure.dart';
import 'package:crypto_research_app/feature/market/domain/usecase/get_coins_usecase.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/dependencies/injection.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();
  // TEMPORARY: remove after the coin list page works
  try {
    final coins = await getIt<GetCoinsUseCase>()(perPage: 3);
    debugPrint(coins.map((c) => '${c.name} \$${c.currentPrice}').join(' | '));
  } on AppFailure catch (e) {
    debugPrint('Failure: ${e.message}');
  }
  runApp(const CryptoApp());
}

class CryptoApp extends StatelessWidget {
  const CryptoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: getIt<ThemeCubit>(),
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, mode) {
          return MaterialApp(
            title: 'Crypto Research',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: mode,
            home: const _TempHome(),
          );
        },
      ),
    );
  }
}

// Temporary screen, only to test the theme switch. We'll replace it with
// the real router and pages soon.
class _TempHome extends StatelessWidget {
  const _TempHome();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Crypto Research')),
      body: Center(
        child: SwitchListTile(
          title: const Text('Dark mode'),
          value: isDark,
          onChanged: (v) => context.read<ThemeCubit>().setDark(v),
        ),
      ),
    );
  }
}