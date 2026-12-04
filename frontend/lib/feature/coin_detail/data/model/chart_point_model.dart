import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_point.dart';

class ChartPointModel {
  const ChartPointModel({required this.timestampMs, required this.price});

  final int timestampMs;
  final double price;

  /// The Worker sends each point as [timestampMs, price].
  factory ChartPointModel.fromList(List<dynamic> list) => ChartPointModel(
        timestampMs: (list[0] as num).toInt(),
        price: (list[1] as num).toDouble(),
      );

  ChartPoint toEntity() => ChartPoint(
        time: DateTime.fromMillisecondsSinceEpoch(timestampMs),
        price: price,
      );
}