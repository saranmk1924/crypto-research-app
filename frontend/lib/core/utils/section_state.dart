import 'package:equatable/equatable.dart';

enum LoadStatus { loading, success, failure }

/// The state of ONE independently loaded part of a screen.
class SectionState<T> extends Equatable {
  const SectionState({this.status = LoadStatus.loading, this.data, this.error});

  final LoadStatus status;
  final T? data;
  final String? error;

  /// Loading again, but keep showing the old data meanwhile.
  SectionState<T> asLoading() =>
      SectionState(status: LoadStatus.loading, data: data);

  SectionState<T> loaded(T value) =>
      SectionState(status: LoadStatus.success, data: value);

  /// Failed, but keep the old data if we have any.
  SectionState<T> failed(String message) =>
      SectionState(status: LoadStatus.failure, data: data, error: message);

  @override
  List<Object?> get props => [status, data, error];
}