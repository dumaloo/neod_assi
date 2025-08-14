class AppException implements Exception {
  final String message;
  final ExceptionType type;
  final Object? cause;

  AppException(this.message, this.type, {this.cause});

  @override
  String toString() => 'AppException($type): $message';
}

enum ExceptionType { network, server, parsing, unknown }
