import 'package:dio/dio.dart';
import 'package:laptix/Core/network/failure.dart';

class ApiErrorHandler {
  static Failure handle(Object error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return const Failure(
            'Connection timed out. Please try again.',
            isNetwork: true,
          );
        case DioExceptionType.connectionError:
          return const Failure(
            'Could not connect to the server. Make sure the API is running.',
            isNetwork: true,
          );
        case DioExceptionType.badResponse:
          final data = error.response?.data;
          if (data is Map && data['error'] != null) {
            return Failure(data['error'].toString());
          }
          return Failure('Server error (${error.response?.statusCode}).');
        case DioExceptionType.cancel:
          return const Failure('Request cancelled.');
        default:
          return const Failure('Something went wrong.', isNetwork: true);
      }
    }
    return const Failure('Unexpected error.');
  }
}