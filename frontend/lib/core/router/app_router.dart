// lib/core/router/app_router.dart
import 'package:crypto_research_app/feature/market_stats/presentation/pages/market_stats_page.dart';
import 'package:crypto_research_app/feature/watchlist/presentation/pages/watchlist_page.dart';
import 'package:go_router/go_router.dart';
import 'package:crypto_research_app/core/router/home_shell.dart';
import 'package:crypto_research_app/feature/coin_detail/presentation/pages/coin_detail_page.dart';
import 'package:crypto_research_app/feature/market/presentation/pages/coin_list_page.dart';

/// App navigation (GoRouter).
///  - Three bottom tabs inside HomeShell: /markets, /watchlist, /stats
///  - One full-screen route outside the tabs: /coin/:id (coin detail)
final GoRouter appRouter = GoRouter(
  initialLocation: '/markets',
  routes: [
    // indexedStack keeps each tab alive, so scroll position and loaded data
    // are preserved when switching tabs.
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => HomeShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/markets', builder: (_, _) => const CoinListPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/watchlist',
              builder: (_, _) => const WatchlistPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/stats',
              builder: (_, _) => const MarketStatsPage(),
            ),
          ],
        ),
      ],
    ),
    // Detail page is outside the shell, so it opens over the bottom bar.
    // The coin id comes from the URL, e.g. /coin/bitcoin.
    GoRoute(
      path: '/coin/:id',
      builder: (_, state) =>
          CoinDetailPage(coinId: state.pathParameters['id']!),
    ),
  ],
);