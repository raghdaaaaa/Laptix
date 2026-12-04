import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laptix/Core/network/api_error_handler.dart';
import 'package:laptix/Core/network/failure.dart';
import 'package:laptix/cubits/checker/checker_state.dart';
import 'package:laptix/services/api_service.dart';

class CheckerCubit extends Cubit<CheckerState> {
  CheckerCubit({ApiService? apiService})
    : _apiService = apiService ?? ApiService(),
      super(const CheckerInitial());

  final ApiService _apiService;

  Future<void> checkLaptop({
    required String cpu,
    required int ram,
    required int storage,
    required String gpu,
  }) async {
    emit(const CheckerLoading());
    try {
      final result = await _apiService.checkLaptop(
        cpu: cpu,
        ram: ram,
        storage: storage,
        gpu: gpu,
      );
      if (isClosed) return;
      emit(CheckerLoaded(result));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(CheckerError(failure));
    } catch (error) {
      if (isClosed) return;
      emit(CheckerError(ApiErrorHandler.handle(error)));
    }
  }
}
