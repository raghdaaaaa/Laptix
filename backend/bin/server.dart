import 'dart:io';

import 'package:laptix_api/api/server.dart';

Future<void> main() async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;
  final server = await startServer(port);
  print('Laptix API running on http://localhost:${server.port}');
}
