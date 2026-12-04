import 'package:crypto_research_app/feature/market_stats/presentation/pages/market_stats_page.dart';
import 'package:crypto_research_app/feature/watchlist/presentation/pages/watchlist_page.dart';
import 'package:go_router/go_router.dart';
import 'package:crypto_research_app/core/router/home_shell.dart';
import 'package:crypto_research_app/feature/coin_detail/presentation/pages/coin_detail_page.dart';
import 'package:crypto_research_app/feature/market/presentation/pages/coin_list_page.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/markets',
  routes: [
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
    GoRoute(
      path: '/coin/:id',
      builder: (_, state) =>
          CoinDetailPage(coinId: state.pathParameters['id']!),
    ),
  ],
);
