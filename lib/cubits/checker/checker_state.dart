import 'package:laptix/Core/network/failure.dart';
import 'package:laptix/models/checker_result.dart';

sealed class CheckerState {
  const CheckerState();
}

final class CheckerInitial extends CheckerState {
  const CheckerInitial();
}

final class CheckerLoading extends CheckerState {
  const CheckerLoading();
}

final class CheckerLoaded extends CheckerState {
  const CheckerLoaded(this.result);

  final CheckerResult result;
}

final class CheckerError extends CheckerState {
  const CheckerError(this.failure);

  final Failure failure;
}
