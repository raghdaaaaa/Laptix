import 'dart:io';

import 'package:laptix_api/api/router.dart';

Future<HttpServer> startServer(int port) async {
  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  server.listen(handleRequest);
  return server;
}
