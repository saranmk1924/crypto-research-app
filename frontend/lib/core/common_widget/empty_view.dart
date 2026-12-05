// lib/core/common_widget/empty_view.dart
import 'package:material_ui/material_ui.dart';

/// Shared "nothing to show" placeholder (no search results, empty watchlist,
/// etc.). Shows a large icon with a centered message.
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.message,
    this.icon = Icons.search_off_rounded,
  });

  /// Text explaining why the list is empty.
  final String message;

  /// Icon shown above the message (defaults to a "no results" icon).
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}