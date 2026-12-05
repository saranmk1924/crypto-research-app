// lib/feature/coin_detail/domain/entity/chart_point.dart
import 'package:equatable/equatable.dart';

/// One point on the price chart: the price at a moment in time.
class ChartPoint extends Equatable {
  const ChartPoint({required this.time, required this.price});

  final DateTime time;
  final double price;

  @override
  List<Object?> get props => [time, price];
}