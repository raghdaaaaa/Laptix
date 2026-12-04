import 'package:laptix_api/api/api_exception.dart';
import 'package:laptix_api/data/requirements_data.dart';
import 'package:laptix_api/services/recommendation_engine.dart';

String _oneOf(Object? value, String field, Iterable<String> allowed) {
  if (value is! String || !allowed.contains(value)) {
    throw ApiException(
      400,
      '"$field" must be one of: ${allowed.join(', ')}',
    );
  }
  return value;
}

int _positiveInt(Object? value, String field, int max) {
  if (value is! int || value <= 0 || value > max) {
    throw ApiException(400, '"$field" must be a whole number between 1 and $max');
  }
  return value;
}

class RecommendationInput {
  RecommendationInput(this.major, this.usages, this.budget);

  final String major;
  final List<String> usages;
  final String budget;

  factory RecommendationInput.fromJson(Map<String, dynamic> json) {
    final major = _oneOf(json['major'], 'major', majorMinimums.keys);
    final budget = _oneOf(json['budget'], 'budget', budgetCaps.keys);

    final rawUsages = json['usages'];
    if (rawUsages is! List || rawUsages.isEmpty) {
      throw ApiException(400, '"usages" must be a non-empty list');
    }
    final usages = [
      for (final u in rawUsages) _oneOf(u, 'usages[]', requirements.keys),
    ];
    return RecommendationInput(major, usages, budget);
  }
}

class CheckInput {
  CheckInput(this.cpu, this.ram, this.storage, this.gpu);

  final String cpu;
  final int ram;
  final int storage;
  final String gpu;

  factory CheckInput.fromJson(Map<String, dynamic> json) {
    return CheckInput(
      _oneOf(json['cpu'], 'cpu', RecommendationEngine.cpuLevels.keys),
      _positiveInt(json['ram'], 'ram', 1024),
      _positiveInt(json['storage'], 'storage', 16384),
      _oneOf(json['gpu'], 'gpu', RecommendationEngine.gpuLevels.keys),
    );
  }
}
