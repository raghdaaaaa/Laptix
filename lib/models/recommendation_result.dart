class RecommendationResult {
  final String cpu;
  final int ram;
  final int storage;
  final String gpu;

  final String cpuReason;

  final String ramReason;
  final String storageReason;
  final String gpuReason;

  final String? budgetWarning;

  RecommendationResult({
    required this.cpu,
    required this.ram,
    required this.storage,
    required this.gpu,
    required this.cpuReason,
    required this.ramReason,
    required this.storageReason,
    required this.gpuReason,
    this.budgetWarning,
  });

  factory RecommendationResult.fromJson(Map<String, dynamic> json) =>
      RecommendationResult(
        cpu: json['cpu'] as String,
        ram: json['ram'] as int,
        storage: json['storage'] as int,
        gpu: json['gpu'] as String,
        cpuReason: json['cpuReason'] as String,
        ramReason: json['ramReason'] as String,
        storageReason: json['storageReason'] as String,
        gpuReason: json['gpuReason'] as String,
        budgetWarning: json['budgetWarning'] as String?,
      );
}
