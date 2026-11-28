/// Failure categories surfaced to the UI.
enum ApiErrorKind {
  network,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  validation,
  conflict,
  server,
  unknown,
}

class ApiException implements Exception {
  const ApiException(this.kind, this.message, {this.statusCode});

  final ApiErrorKind kind;

  /// Backend message when available (Nest sends a string or a list of strings).
  final String message;
  final int? statusCode;

  @override
  String toString() => 'ApiException($kind, $statusCode, $message)';
}
