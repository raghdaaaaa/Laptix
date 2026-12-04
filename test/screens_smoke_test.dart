import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laptix/cubits/checker/checker_cubit.dart';
import 'package:laptix/cubits/recommendation/recommendation_cubit.dart';
import 'package:laptix/models/checker_result.dart';
import 'package:laptix/models/recommendation_result.dart';
import 'package:laptix/models/spec_status.dart';
import 'package:laptix/models/student_profile.dart';
import 'package:laptix/screens/budget_screen.dart';
import 'package:laptix/screens/home_screen.dart';
import 'package:laptix/screens/laptop_checker_screen.dart';
import 'package:laptix/screens/major_screen.dart';
import 'package:laptix/screens/recommendation_screen.dart';
import 'package:laptix/screens/usage_screen.dart';
import 'package:laptix/services/api_service.dart';
import 'package:laptix/widgets/bottom_nav_bar.dart';
import 'package:laptix/widgets/primary_button.dart';

class _FakeApiService implements ApiService {
  @override
  Future<RecommendationResult> getRecommendation({
    required String major,
    required List<String> usages,
    required String budget,
  }) async {
    return RecommendationResult(
      cpu: 'Medium',
      ram: 16,
      storage: 512,
      gpu: 'Integrated',
      cpuReason: 'Medium CPU',
      ramReason: '16 GB RAM',
      storageReason: '512 GB SSD',
      gpuReason: 'Integrated GPU',
    );
  }

  @override
  Future<CheckerResult> checkLaptop({
    required String cpu,
    required int ram,
    required int storage,
    required String gpu,
  }) async {
    return CheckerResult(
      level: SuitabilityLevel.moderate,
      matchedUsages: 5,
      totalUsages: 10,
      suitableFor: ['Study', 'Programming'],
      notSuitableFor: ['Gaming'],
      cpuReason: 'Medium CPU',
      ramReason: '16 GB RAM',
      storageReason: '512 GB SSD',
      gpuReason: 'Integrated GPU',
      cpuStatus: SpecStatus.optimal,
      ramStatus: SpecStatus.good,
      storageStatus: SpecStatus.good,
      gpuStatus: SpecStatus.good,
    );
  }
}

void main() {
  const testSize = Size(390, 844);

  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
          size: testSize,
          textScaler: TextScaler.linear(1.0),
        ),
        child: child,
      ),
    );
  }

  StudentProfile createTestProfile() {
    return StudentProfile(
      major: 'Computer Science',
      usages: ['Programming', 'Study'],
      budget: r'$1,200 - $1,800',
    );
  }

  testWidgets('Home screen renders without errors, nav at bottom', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp(const HomeScreen()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(CustomBottomNavBar), findsOneWidget);
    expect(find.textContaining('Find the right'), findsOneWidget);
  });

  testWidgets('Major screen renders without errors', (tester) async {
    await tester.pumpWidget(buildTestApp(const MajorScreen()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(CustomBottomNavBar), findsNothing);
    expect(find.textContaining('major'), findsOneWidget);
  });

  testWidgets('Usage screen renders without errors', (tester) async {
    final profile = StudentProfile(
      major: 'Computer Science',
      usages: [],
      budget: '',
    );
    await tester.pumpWidget(buildTestApp(UsageScreen(profile: profile)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(CustomBottomNavBar), findsNothing);
    expect(find.textContaining('laptop for'), findsOneWidget);
  });

  testWidgets('Budget screen renders without errors', (tester) async {
    final profile = StudentProfile(
      major: 'Computer Science',
      usages: ['Programming'],
      budget: '',
    );
    await tester.pumpWidget(buildTestApp(BudgetScreen(profile: profile)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(CustomBottomNavBar), findsNothing);
    expect(find.byType(PrimaryButton), findsOneWidget);
    expect(find.text('Show Recommendations'), findsOneWidget);
  });

  testWidgets('Recommendation screen renders without errors', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        BlocProvider(
          create: (_) => RecommendationCubit(apiService: _FakeApiService()),
          child: RecommendationScreen(profile: createTestProfile()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(CustomBottomNavBar), findsNothing);
    expect(find.textContaining('Match'), findsOneWidget);
  });

  testWidgets('Laptop Checker screen renders without errors', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        BlocProvider(
          create: (_) => CheckerCubit(apiService: _FakeApiService()),
          child: const LaptopCheckerScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(CustomBottomNavBar), findsOneWidget);
    expect(find.textContaining('Check a Laptop'), findsOneWidget);
  });
}
