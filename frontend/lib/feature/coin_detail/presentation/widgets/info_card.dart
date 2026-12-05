// lib/feature/coin_detail/presentation/widgets/info_card.dart
import 'package:material_ui/material_ui.dart';

/// One "label: value" line inside an InfoCard.
/// `color` is optional and used to tint the value (e.g. green/red for %).
class InfoRow {
  const InfoRow(this.label, this.value, {this.color});
  final String label;
  final String value;
  final Color? color;
}

/// Card with a title and a list of label/value rows
/// (used for Market stats, Supply and Price change).
class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.title, required this.rows});

  final String title;
  final List<InfoRow> rows;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: scheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            // Label on the left (muted), value on the right (bold).
            for (final row in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(row.label, style: TextStyle(color: scheme.onSurfaceVariant)),
                    Text(row.value,
                        style: TextStyle(
                            fontWeight: FontWeight.w600, color: row.color)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Card with a title and a block of plain text (used for the coin's
/// "About" description).
class InfoCardText extends StatelessWidget {
  const InfoCardText({super.key, required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(text),
          ],
        ),
      ),
    );
  }
}