// lib/feature/coin_detail/data/model/chart_point_model.dart
import 'package:crypto_research_app/feature/coin_detail/domain/entity/chart_point.dart';

/// Data-layer model for one point on the price chart.
class ChartPointModel {
  const ChartPointModel({required this.timestampMs, required this.price});

  final int timestampMs;
  final double price;

  /// The Worker sends each point as [timestampMs, price].
  /// `num` is used because JSON may give an int or a double.
  factory ChartPointModel.fromList(List<dynamic> list) => ChartPointModel(
        timestampMs: (list[0] as num).toInt(),
        price: (list[1] as num).toDouble(),
      );

  /// Converts to the domain entity (milliseconds -> DateTime).
  ChartPoint toEntity() => ChartPoint(
        time: DateTime.fromMillisecondsSinceEpoch(timestampMs),
        price: price,
      );
}