import 'package:equatable/equatable.dart';

enum StateStatus { initial, loading, success, error }

class BaseState<T> extends Equatable {
  final StateStatus status;
  final T? data;
  final String? error;

  const BaseState({
    this.status = StateStatus.initial,
    this.data,
    this.error,
  });

  const BaseState.initial()
      : status = StateStatus.initial,
        data = null,
        error = null;

  const BaseState.loading()
      : status = StateStatus.loading,
        data = null,
        error = null;

  const BaseState.success(this.data)
      : status = StateStatus.success,
        error = null;

  const BaseState.error(this.error)
      : status = StateStatus.error,
        data = null;

  bool get isInitial => status == StateStatus.initial;
  bool get isLoading => status == StateStatus.loading;
  bool get isSuccess => status == StateStatus.success;
  bool get isError => status == StateStatus.error;

  BaseState<T> copyWith({
    StateStatus? status,
    T? data,
    String? error,
    bool clearData = false,
    bool clearError = false,
  }) {
    return BaseState<T>(
      status: status ?? this.status,
      data: clearData ? null : (data ?? this.data),
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [status, data, error];
}
