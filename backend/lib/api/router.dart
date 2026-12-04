import 'dart:convert';
import 'dart:io';

import 'package:laptix_api/api/api_exception.dart';
import 'package:laptix_api/api/validators.dart';
import 'package:laptix_api/data/requirements_data.dart';
import 'package:laptix_api/services/laptop_checker_service.dart';
import 'package:laptix_api/services/recommendation_engine.dart';

typedef Handler = Future<Object> Function(HttpRequest request);

final _engine = RecommendationEngine();
final _checker = LaptopCheckerService();

final Map<String, Map<String, Handler>> _routes = {
  '/health': {
    'GET': (_) async => {'status': 'ok'},
  },
  '/majors': {
    'GET': (_) async => {'majors': majorMinimums.keys.toList()},
  },
  '/usages': {
    'GET': (_) async => {'usages': requirements.keys.toList()},
  },
  '/budgets': {
    'GET': (_) async => {'budgets': budgetOptions},
  },
  '/recommendations': {'POST': _recommend},
  '/checks': {'POST': _check},
};

Future<Object> _recommend(HttpRequest request) async {
  final input = RecommendationInput.fromJson(await _readJsonBody(request));
  final result = _engine.recommend(
    major: input.major,
    usages: input.usages,
    budget: input.budget,
  );
  return result.toJson();
}

Future<Object> _check(HttpRequest request) async {
  final input = CheckInput.fromJson(await _readJsonBody(request));
  final result = _checker.check(
    cpu: input.cpu,
    ram: input.ram,
    storage: input.storage,
    gpu: input.gpu,
  );
  return result.toJson();
}

Future<Map<String, dynamic>> _readJsonBody(HttpRequest request) async {
  final body = await utf8.decoder.bind(request).join();
  try {
    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) return decoded;
  } on FormatException {}
  throw ApiException(400, 'Request body must be a valid JSON object');
}

Future<void> _send(HttpResponse response, int status, Object body) async {
  response
    ..statusCode = status
    ..headers.contentType = ContentType('application', 'json', charset: 'utf-8')
    ..write(jsonEncode(body));
  await response.close();
}

Future<void> handleRequest(HttpRequest request) async {
  final response = request.response;
  response.headers
    ..set('Access-Control-Allow-Origin', '*')
    ..set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
    ..set('Access-Control-Allow-Headers', 'Content-Type');

  try {
    if (request.method == 'OPTIONS') {
      response.statusCode = HttpStatus.noContent;
      await response.close();
      return;
    }

    final methods = _routes[request.uri.path];
    if (methods == null) throw ApiException(404, 'Route not found');

    final handler = methods[request.method];
    if (handler == null) {
      response.headers.set('Allow', methods.keys.join(', '));
      throw ApiException(405, 'Method ${request.method} not allowed here');
    }

    await _send(response, 200, await handler(request));
  } on ApiException catch (e) {
    await _send(response, e.status, {'error': e.message});
  } catch (e, st) {
    stderr.writeln('Unhandled error: $e\n$st');
    await _send(response, 500, {'error': 'Internal server error'});
  }
}
