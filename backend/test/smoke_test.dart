// Run with: dart run test/smoke_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:laptix_api/api/server.dart';
import 'package:laptix_api/data/requirements_data.dart';

int _failures = 0;
void expectTrue(bool ok, String name) {
  print('${ok ? 'PASS' : 'FAIL'}  $name');
  if (!ok) _failures++;
}

Future<(int, Map<String, dynamic>)> call(
  HttpClient client,
  int port,
  String method,
  String path, [
  String? body,
]) async {
  final req = await client.openUrl(method, Uri.parse('http://localhost:$port$path'));
  if (body != null) {
    req.headers.contentType = ContentType.json;
    req.write(body);
  }
  final res = await req.close();
  final text = await utf8.decoder.bind(res).join();
  return (res.statusCode, jsonDecode(text) as Map<String, dynamic>);
}

Future<void> main() async {
  final server = await startServer(0);
  final port = server.port;
  final c = HttpClient();

  var (s, j) = await call(c, port, 'GET', '/health');
  expectTrue(s == 200 && j['status'] == 'ok', 'GET /health');

  (s, j) = await call(c, port, 'GET', '/majors');
  expectTrue(s == 200 && (j['majors'] as List).length == 6, 'GET /majors -> 6');

  (s, j) = await call(c, port, 'GET', '/usages');
  expectTrue(s == 200 && (j['usages'] as List).length == 10, 'GET /usages -> 10');

  (s, j) = await call(c, port, 'GET', '/budgets');
  final budgets = (j['budgets'] as List).cast<Map<String, dynamic>>();
  expectTrue(
    s == 200 &&
        budgets.length == 4 &&
        budgets.every((b) => budgetCaps.containsKey(b['value'])),
    'GET /budgets -> 4, all match budgetCaps',
  );

  (s, j) = await call(c, port, 'POST', '/recommendations',
      jsonEncode({
        'major': 'Computer Science',
        'usages': ['Programming', 'Android Development', 'Study'],
        'budget': 'EGP 25,000 - 40,000',
      }));
  expectTrue(
    s == 200 &&
        j['cpu'] == 'Medium' &&
        j['ram'] == 16 &&
        j['storage'] == 512 &&
        j['gpu'] == 'Integrated' &&
        (j['budgetWarning'] as String).contains('Lowered: CPU'),
    'POST /recommendations CS + mid-range lowers CPU',
  );

  (s, j) = await call(c, port, 'POST', '/recommendations',
      jsonEncode({'major': 'Nope', 'usages': ['Study'], 'budget': 'EGP 15,000 - 25,000'}));
  expectTrue(s == 400 && j.containsKey('error'), 'unknown major -> 400');

  (s, j) = await call(c, port, 'POST', '/recommendations',
      jsonEncode({'major': 'Business', 'usages': [], 'budget': 'EGP 15,000 - 25,000'}));
  expectTrue(s == 400, 'empty usages -> 400');

  (s, j) = await call(c, port, 'POST', '/recommendations', '{not json');
  expectTrue(s == 400, 'invalid JSON -> 400');

  (s, j) = await call(c, port, 'POST', '/checks',
      jsonEncode({'cpu': 'High', 'ram': 64, 'storage': 256, 'gpu': 'Dedicated'}));
  expectTrue(
    s == 200 && j['level'] == 'limited' && j['matchedUsages'] == 2,
    'POST /checks limited (2 suitable)',
  );

  (s, j) = await call(c, port, 'POST', '/checks',
      jsonEncode({'cpu': 'High', 'ram': 64, 'storage': 1024, 'gpu': 'Dedicated'}));
  expectTrue(
    s == 200 && j['level'] == 'high' && j['matchedUsages'] == j['totalUsages'],
    'POST /checks high (all suitable)',
  );

  (s, j) = await call(c, port, 'POST', '/checks',
      jsonEncode({'cpu': 'i7', 'ram': 16, 'storage': 512, 'gpu': 'Integrated'}));
  expectTrue(s == 400, 'invalid cpu -> 400');

  (s, j) = await call(c, port, 'GET', '/recommendations');
  expectTrue(s == 405, 'GET /recommendations -> 405');

  (s, j) = await call(c, port, 'GET', '/nope');
  expectTrue(s == 404, 'unknown route -> 404');

  c.close();
  await server.close();
  print(_failures == 0 ? '\nAll tests passed.' : '\n$_failures test(s) failed.');
  exit(_failures == 0 ? 0 : 1);
}
