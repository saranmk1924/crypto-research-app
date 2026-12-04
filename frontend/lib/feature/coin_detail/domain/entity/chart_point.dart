import 'package:equatable/equatable.dart';

class ChartPoint extends Equatable {
  const ChartPoint({required this.time, required this.price});

  final DateTime time;
  final double price;

  @override
  List<Object?> get props => [time, price];
}