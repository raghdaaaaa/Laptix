import 'package:laptix/Core/network/failure.dart';
import 'package:laptix/models/recommendation_result.dart';

sealed class RecommendationState {
  const RecommendationState();
}

final class RecommendationInitial extends RecommendationState {
  const RecommendationInitial();
}

final class RecommendationLoading extends RecommendationState {
  const RecommendationLoading();
}

final class RecommendationLoaded extends RecommendationState {
  const RecommendationLoaded(this.result);

  final RecommendationResult result;
}

final class RecommendationError extends RecommendationState {
  const RecommendationError(this.failure);

  final Failure failure;
}
