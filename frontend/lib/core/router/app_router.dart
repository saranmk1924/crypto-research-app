import 'package:crypto_research_app/feature/watchlist/presentation/pages/watchlist_page.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
              builder: (_, _) => const _Placeholder('Market stats'),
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

// Temporary: replaced by the real pages in the next steps.
class _Placeholder extends StatelessWidget {
  const _Placeholder(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: const Center(child: Text('Coming next')),
  );
}
