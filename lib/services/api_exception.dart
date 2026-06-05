/// Domain-level exception used by services and surfaced to UI.
/// UI maps these to user-friendly messages without leaking internals.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? code;

  const ApiException(this.message, {this.statusCode, this.code});

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class NetworkException extends ApiException {
  const NetworkException()
      : super('Sin conexión. Verifica tu internet e intenta de nuevo.', code: 'network');
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException()
      : super('Sesión expirada. Inicia sesión nuevamente.', statusCode: 401, code: 'unauthorized');
}

class ValidationException extends ApiException {
  final Map<String, String> fieldErrors;
  ValidationException(super.message, {this.fieldErrors = const {}})
      : super(statusCode: 422, code: 'validation');
}
