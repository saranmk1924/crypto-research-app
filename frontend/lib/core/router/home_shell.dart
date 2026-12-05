// lib/core/router/home_shell.dart
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Main scaffold that holds the bottom navigation bar.
/// The current tab's page is shown in `body` (provided by GoRouter).
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});

  /// GoRouter object that knows the active tab and can switch tabs.
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        height: 65,
        // Tapping the already-selected tab resets it to its first page.
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        // Order must match the branch order in app_router.dart.
        destinations: const [
          NavigationDestination(icon: Icon(Icons.show_chart), label: 'Markets'),
          NavigationDestination(
            icon: Icon(Icons.star_border),
            label: 'Watchlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            label: 'Stats',
          ),
        ],
      ),
    );
  }
}