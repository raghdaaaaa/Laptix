import 'package:laptix/models/spec_status.dart';

enum SuitabilityLevel { high, moderate, limited }

class CheckerResult {
  const CheckerResult({
    required this.level,
    required this.matchedUsages,
    required this.totalUsages,
    required this.suitableFor,
    required this.notSuitableFor,
    required this.cpuReason,
    required this.ramReason,
    required this.storageReason,
    required this.gpuReason,
    required this.cpuStatus,
    required this.ramStatus,
    required this.storageStatus,
    required this.gpuStatus,
  });

  final SuitabilityLevel level;
  final int matchedUsages;
  final int totalUsages;
  final List<String> suitableFor;
  final List<String> notSuitableFor;
  final String cpuReason;
  final String ramReason;
  final String storageReason;
  final String gpuReason;
  final SpecStatus cpuStatus;
  final SpecStatus ramStatus;
  final SpecStatus storageStatus;
  final SpecStatus gpuStatus;

  factory CheckerResult.fromJson(Map<String, dynamic> json) => CheckerResult(
    level: SuitabilityLevel.values.byName(json['level'] as String),
    matchedUsages: json['matchedUsages'] as int,
    totalUsages: json['totalUsages'] as int,
    suitableFor: List<String>.from(json['suitableFor'] as List),
    notSuitableFor: List<String>.from(json['notSuitableFor'] as List),
    cpuReason: json['cpuReason'] as String,
    ramReason: json['ramReason'] as String,
    storageReason: json['storageReason'] as String,
    gpuReason: json['gpuReason'] as String,
    cpuStatus: SpecStatus.values.byName(json['cpuStatus'] as String),
    ramStatus: SpecStatus.values.byName(json['ramStatus'] as String),
    storageStatus: SpecStatus.values.byName(json['storageStatus'] as String),
    gpuStatus: SpecStatus.values.byName(json['gpuStatus'] as String),
  );
}
