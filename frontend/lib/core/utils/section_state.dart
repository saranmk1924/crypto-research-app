// lib/core/utils/section_state.dart
import 'package:equatable/equatable.dart';

enum LoadStatus { loading, success, failure }

/// The state of ONE independently loaded part of a screen.
/// Coin detail and Market Stats use one of these per request (info, chart,
/// trending, ...), so a failed request only affects its own section and the
/// rest of the screen keeps working.
class SectionState<T> extends Equatable {
  // A new section starts in the loading state.
  const SectionState({this.status = LoadStatus.loading, this.data, this.error});

  final LoadStatus status;

  /// Latest loaded value (null until the first success).
  final T? data;

  /// Error message to show when status is failure.
  final String? error;

  /// Loading again, but keep showing the old data meanwhile.
  SectionState<T> asLoading() =>
      SectionState(status: LoadStatus.loading, data: data);

  /// Request succeeded: store the new data and clear any error.
  SectionState<T> loaded(T value) =>
      SectionState(status: LoadStatus.success, data: value);

  /// Failed, but keep the old data if we have any.
  SectionState<T> failed(String message) =>
      SectionState(status: LoadStatus.failure, data: data, error: message);

  // Equatable: the bloc only rebuilds the UI when one of these actually changes.
  @override
  List<Object?> get props => [status, data, error];
}