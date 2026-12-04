import 'package:dio/dio.dart';
import 'package:laptix/Core/network/api_constants.dart';
import 'package:laptix/Core/network/api_error_handler.dart';
import 'package:laptix/Core/network/dio_factory.dart';
import 'package:laptix/models/checker_result.dart';
import 'package:laptix/models/recommendation_result.dart';

class ApiService {
  ApiService({Dio? dio}) : _dio = dio ?? DioFactory.getDio();

  final Dio _dio;

  Future<RecommendationResult> getRecommendation({
    required String major,
    required List<String> usages,
    required String budget,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.recommendations,
        data: {'major': major, 'usages': usages, 'budget': budget},
      );
      return RecommendationResult.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (error) {
      throw ApiErrorHandler.handle(error);
    }
  }

  Future<CheckerResult> checkLaptop({
    required String cpu,
    required int ram,
    required int storage,
    required String gpu,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.checks,
        data: {'cpu': cpu, 'ram': ram, 'storage': storage, 'gpu': gpu},
      );
      return CheckerResult.fromJson(response.data as Map<String, dynamic>);
    } catch (error) {
      throw ApiErrorHandler.handle(error);
    }
  }
}
