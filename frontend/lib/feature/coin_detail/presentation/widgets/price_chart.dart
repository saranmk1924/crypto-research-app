// lib/feature/coin_detail/presentation/widgets/price_chart.dart
import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:crypto_research_app/core/common_widget/empty_view.dart';
import 'package:crypto_research_app/core/common_widget/error_view.dart';
import 'package:crypto_research_app/core/theme/app_theme.dart';
import 'package:crypto_research_app/core/utils/formatters.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_point.dart';
import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_range.dart';
import 'package:crypto_research_app/feature/coin_detail/presentation/bloc/coin_detail_bloc.dart';
import 'package:crypto_research_app/feature/coin_detail/presentation/bloc/coin_detail_event.dart';
import 'package:crypto_research_app/feature/coin_detail/presentation/bloc/coin_detail_state.dart';

/// Chart section of the detail screen: the chart itself (or its loading /
/// error / empty state) plus the 1D / 7D / 30D / 90D / 1Y range selector.
class PriceChart extends StatelessWidget {
  const PriceChart({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CoinDetailBloc>();
    return BlocBuilder<CoinDetailBloc, CoinDetailState>(
      // Rebuild only for chart-related changes, not when detail data changes.
      buildWhen: (p, c) =>
          p.chartStatus != c.chartStatus ||
          p.chartPoints != c.chartPoints ||
          p.chartRange != c.chartRange,
      builder: (context, state) {
        return Column(
          children: [
            SizedBox(height: 260, child: _body(state, bloc)),
            const SizedBox(height: 8),
            // One chip per range; tapping asks the bloc to reload the chart.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final r in ChartRange.values)
                  ChoiceChip(
                    label: Text(r.label),
                    selected: state.chartRange == r,
                    onSelected: (_) => bloc.add(CoinChartRangeChanged(r)),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  /// Picks what to show inside the chart area based on the chart status.
  Widget _body(CoinDetailState state, CoinDetailBloc bloc) {
    switch (state.chartStatus) {
      case SectionStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case SectionStatus.failure:
        return ErrorView(
          message: state.chartError ?? 'Could not load the chart.',
          // Retry = reload the currently selected range.
          onRetry: () => bloc.add(CoinChartRangeChanged(state.chartRange)),
        );
      case SectionStatus.success:
        // A line needs at least 2 points.
        if (state.chartPoints.length < 2) {
          return const EmptyView(
            message: 'No chart data for this period.',
            icon: Icons.show_chart,
          );
        }
        return _Chart(points: state.chartPoints, range: state.chartRange);
    }
  }
}

/// The fl_chart line chart with touch tooltip and a Low/High label row.
class _Chart extends StatelessWidget {
  const _Chart({required this.points, required this.range});

  final List<ChartPoint> points;
  final ChartRange range;

  @override
  Widget build(BuildContext context) {
    // Keep at most ~300 points so long ranges stay smooth.
    final step = math.max(1, (points.length / 300).ceil());
    final sampled = <ChartPoint>[
      for (var i = 0; i < points.length; i += step) points[i],
    ];
    // Make sure the newest price is never dropped by the sampling.
    if (sampled.last != points.last) sampled.add(points.last);

    // x = timestamp in ms, y = price.
    final spots = [
      for (final p in sampled)
        FlSpot(p.time.millisecondsSinceEpoch.toDouble(), p.price),
    ];
    final prices = sampled.map((p) => p.price);
    final minY = prices.reduce(math.min);
    final maxY = prices.reduce(math.max);
    // 10% padding so the line doesn't touch the chart edges; if the price is
    // flat (min == max) use 1% of the price so the chart still has height.
    var pad = (maxY - minY) * 0.1;
    if (pad == 0) pad = maxY * 0.01;

    // Green line if the price ended higher than it started, red otherwise.
    final up = sampled.last.price >= sampled.first.price;
    final color = up ? AppColors.gain : AppColors.loss;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Column(
      children: [
        Expanded(
          child: LineChart(
            LineChartData(
              minY: minY - pad,
              maxY: maxY + pad,
              // Clean look: no grid, axis titles or border.
              gridData: const FlGridData(show: false),
              titlesData: const FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  curveSmoothness: 0.15,
                  color: color,
                  barWidth: 2,
                  dotData: const FlDotData(show: false),
                  // Soft fill under the line.
                  belowBarData: BarAreaData(
                    show: true,
                    color: color.withValues(alpha: 0.12),
                  ),
                ),
              ],
              // Touch/drag shows a tooltip with the price and the date.
              // Time is included only for short ranges (7 days or less).
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  fitInsideHorizontally: true,
                  fitInsideVertically: true,
                  getTooltipItems: (touched) => [
                    for (final s in touched)
                      LineTooltipItem(
                        '${formatPrice(s.y)}\n${formatDateTime(DateTime.fromMillisecondsSinceEpoch(s.x.toInt()), showTime: range.days <= 7)}',
                        const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        // Lowest and highest price of the selected period.
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Low ${formatPrice(minY)}',
              style: TextStyle(fontSize: 12, color: muted),
            ),
            Text(
              'High ${formatPrice(maxY)}',
              style: TextStyle(fontSize: 12, color: muted),
            ),
          ],
        ),
      ],
    );
  }
}