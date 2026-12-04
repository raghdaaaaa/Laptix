import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laptix/Core/network/api_error_handler.dart';
import 'package:laptix/Core/network/failure.dart';
import 'package:laptix/cubits/recommendation/recommendation_state.dart';
import 'package:laptix/models/student_profile.dart';
import 'package:laptix/services/api_service.dart';

class RecommendationCubit extends Cubit<RecommendationState> {
  RecommendationCubit({ApiService? apiService})
    : _apiService = apiService ?? ApiService(),
      super(const RecommendationInitial());

  final ApiService _apiService;

  Future<void> getRecommendation(StudentProfile profile) async {
    emit(const RecommendationLoading());
    try {
      final result = await _apiService.getRecommendation(
        major: profile.major,
        usages: profile.usages,
        budget: profile.budget,
      );
      if (isClosed) return;
      emit(RecommendationLoaded(result));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(RecommendationError(failure));
    } catch (error) {
      if (isClosed) return;
      emit(RecommendationError(ApiErrorHandler.handle(error)));
    }
  }
}
