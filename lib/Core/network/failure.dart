class Failure implements Exception {
  const Failure(this.message, {this.isNetwork = false});

  final String message;
  final bool isNetwork;
}
