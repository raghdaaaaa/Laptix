import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laptix/Core/network/api_constants.dart';
import 'package:laptix/Core/network/failure.dart';
import 'package:laptix/cubits/checker/checker_cubit.dart';
import 'package:laptix/cubits/checker/checker_state.dart';
import 'package:laptix/cubits/recommendation/recommendation_cubit.dart';
import 'package:laptix/cubits/recommendation/recommendation_state.dart';
import 'package:laptix/models/checker_result.dart';
import 'package:laptix/models/recommendation_result.dart';
import 'package:laptix/models/spec_status.dart';
import 'package:laptix/models/student_profile.dart';
import 'package:laptix/screens/laptop_checker_screen.dart';
import 'package:laptix/screens/recommendation_screen.dart';
import 'package:laptix/services/api_service.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => handler(options);

  @override
  void close({bool force = false}) {}
}

class _MockApiService implements ApiService {
  RecommendationResult? recommendationResult;
  CheckerResult? checkerResult;
  Object? error;

  @override
  Future<RecommendationResult> getRecommendation({
    required String major,
    required List<String> usages,
    required String budget,
  }) async {
    if (error != null) throw error!;
    return recommendationResult!;
  }

  @override
  Future<CheckerResult> checkLaptop({
    required String cpu,
    required int ram,
    required int storage,
    required String gpu,
  }) async {
    if (error != null) throw error!;
    return checkerResult!;
  }
}

void main() {
  group('RecommendationCubit', () {
    final profile = StudentProfile(
      major: 'Computer Science',
      usages: ['Programming'],
      budget: 'EGP 25,000 - 40,000',
    );

    test('emits Loading then Loaded when API succeeds', () async {
      final api = _MockApiService()
        ..recommendationResult = RecommendationResult.fromJson({
          'cpu': 'Medium',
          'ram': 16,
          'storage': 512,
          'gpu': 'Integrated',
          'cpuReason': 'Medium CPU',
          'ramReason': '16 GB RAM',
          'storageReason': '512 GB SSD',
          'gpuReason': 'Integrated GPU',
          'budgetWarning': null,
        });

      final cubit = RecommendationCubit(apiService: api);
      expect(cubit.state, isA<RecommendationInitial>());

      final states = <RecommendationState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.getRecommendation(profile);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      await cubit.close();

      expect(states.length, 2);
      expect(states[0], isA<RecommendationLoading>());
      expect(states[1], isA<RecommendationLoaded>());
      final loaded = states[1] as RecommendationLoaded;
      expect(loaded.result.cpu, 'Medium');
      expect(loaded.result.ram, 16);
      expect(loaded.result.budgetWarning, isNull);
    });

    test(
      'emits Loading then Error using ApiErrorHandler on DioException',
      () async {
        final api = _MockApiService()
          ..error = DioException(
            requestOptions: RequestOptions(path: '/recommendations'),
            type: DioExceptionType.connectionError,
          );

        final cubit = RecommendationCubit(apiService: api);
        final states = <RecommendationState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.getRecommendation(profile);
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();
        await cubit.close();

        expect(states.length, 2);
        expect(states[0], isA<RecommendationLoading>());
        expect(states[1], isA<RecommendationError>());
        final err = states[1] as RecommendationError;
        expect(err.failure.message, 'No internet connection.');
        expect(err.failure.isNetwork, isTrue);
      },
    );

    test('preserves Failure thrown by ApiService', () async {
      final api = _MockApiService()..error = const Failure('Route not found');

      final cubit = RecommendationCubit(apiService: api);
      await cubit.getRecommendation(profile);

      expect(cubit.state, isA<RecommendationError>());
      final err = cubit.state as RecommendationError;
      expect(err.failure.message, 'Route not found');
      expect(err.failure.isNetwork, isFalse);
      await cubit.close();
    });
  });

  group('CheckerCubit', () {
    test('emits Loading then Loaded when API succeeds', () async {
      final api = _MockApiService()
        ..checkerResult = CheckerResult.fromJson({
          'level': 'high',
          'matchedUsages': 10,
          'totalUsages': 10,
          'suitableFor': ['Study', 'Programming'],
          'notSuitableFor': <String>[],
          'cpuReason': 'High CPU',
          'ramReason': '32 GB RAM',
          'storageReason': '1 TB SSD',
          'gpuReason': 'Dedicated GPU',
          'cpuStatus': 'optimal',
          'ramStatus': 'perfect',
          'storageStatus': 'optimal',
          'gpuStatus': 'optimal',
        });

      final cubit = CheckerCubit(apiService: api);
      expect(cubit.state, isA<CheckerInitial>());

      final states = <CheckerState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.checkLaptop(
        cpu: 'High',
        ram: 64,
        storage: 1024,
        gpu: 'Dedicated',
      );
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      await cubit.close();

      expect(states.length, 2);
      expect(states[0], isA<CheckerLoading>());
      expect(states[1], isA<CheckerLoaded>());
      final loaded = states[1] as CheckerLoaded;
      expect(loaded.result.level, SuitabilityLevel.high);
      expect(loaded.result.ramStatus, SpecStatus.perfect);
      expect(loaded.result.suitableFor, ['Study', 'Programming']);
    });

    test(
      'emits Loading then Error using ApiErrorHandler on badResponse',
      () async {
        final api = _MockApiService()
          ..error = DioException(
            requestOptions: RequestOptions(path: '/checks'),
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: RequestOptions(path: '/checks'),
              statusCode: 400,
              data: {'error': 'Invalid cpu'},
            ),
          );

        final cubit = CheckerCubit(apiService: api);
        await cubit.checkLaptop(
          cpu: 'i7',
          ram: 16,
          storage: 512,
          gpu: 'Integrated',
        );

        expect(cubit.state, isA<CheckerError>());
        final err = cubit.state as CheckerError;
        expect(err.failure.message, 'Invalid cpu');
        expect(err.failure.isNetwork, isFalse);
        await cubit.close();
      },
    );
  });

  group('ApiService', () {
    test(
      'getRecommendation posts payload and parses RecommendationResult',
      () async {
        late RequestOptions captured;
        final dio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl))
          ..httpClientAdapter = _StubAdapter((options) async {
            captured = options;
            return ResponseBody.fromString(
              jsonEncode({
                'cpu': 'Medium',
                'ram': 16,
                'storage': 512,
                'gpu': 'Integrated',
                'cpuReason': 'CPU reason',
                'ramReason': 'RAM reason',
                'storageReason': 'Storage reason',
                'gpuReason': 'GPU reason',
                'budgetWarning': null,
              }),
              200,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          });

        final service = ApiService(dio: dio);
        final result = await service.getRecommendation(
          major: 'Computer Science',
          usages: ['Programming'],
          budget: 'EGP 25,000 - 40,000',
        );

        expect(captured.path, ApiConstants.recommendations);
        expect(captured.method, 'POST');
        expect(captured.data, {
          'major': 'Computer Science',
          'usages': ['Programming'],
          'budget': 'EGP 25,000 - 40,000',
        });
        expect(result.cpu, 'Medium');
        expect(result.ram, 16);
      },
    );

    test(
      'checkLaptop throws Failure from ApiErrorHandler on 400 error',
      () async {
        final dio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl))
          ..httpClientAdapter = _StubAdapter((options) async {
            return ResponseBody.fromString(
              jsonEncode({'error': 'Invalid cpu'}),
              400,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          });

        final service = ApiService(dio: dio);
        await expectLater(
          service.checkLaptop(
            cpu: 'i7',
            ram: 16,
            storage: 512,
            gpu: 'Integrated',
          ),
          throwsA(
            isA<Failure>().having((f) => f.message, 'message', 'Invalid cpu'),
          ),
        );
      },
    );
  });

  group('Screen cubit integration', () {
    testWidgets('RecommendationScreen shows error and retries', (tester) async {
      final api = _MockApiService()
        ..error = const Failure('No internet connection.', isNetwork: true);
      final cubit = RecommendationCubit(apiService: api);
      final profile = StudentProfile(
        major: 'Business',
        usages: ['Study'],
        budget: 'EGP 15,000 - 25,000',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: RecommendationScreen(profile: profile),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No internet connection.'), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);

      api.error = null;
      api.recommendationResult = RecommendationResult(
        cpu: 'Basic',
        ram: 8,
        storage: 256,
        gpu: 'Integrated',
        cpuReason: 'Basic CPU',
        ramReason: '8 GB RAM',
        storageReason: '256 GB SSD',
        gpuReason: 'Integrated GPU',
      );

      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Match Found!'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('LaptopCheckerScreen triggers CheckerCubit and shows results', (
      tester,
    ) async {
      final api = _MockApiService()
        ..checkerResult = CheckerResult(
          level: SuitabilityLevel.limited,
          matchedUsages: 2,
          totalUsages: 10,
          suitableFor: ['Study'],
          notSuitableFor: ['Gaming'],
          cpuReason: 'Basic CPU',
          ramReason: '8 GB RAM',
          storageReason: '256 GB SSD',
          gpuReason: 'Integrated GPU',
          cpuStatus: SpecStatus.good,
          ramStatus: SpecStatus.good,
          storageStatus: SpecStatus.good,
          gpuStatus: SpecStatus.good,
        );
      final cubit = CheckerCubit(apiService: api);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: const LaptopCheckerScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Check Compatibility'));
      await tester.pumpAndSettle();

      expect(find.text('2 of 10 use cases supported'), findsOneWidget);

      api.error = const Failure('Server error (500).');
      await tester.tap(find.text('Check Compatibility'));
      await tester.pumpAndSettle();

      expect(find.text('Server error (500).'), findsOneWidget);
      await cubit.close();
    });
  });
}
