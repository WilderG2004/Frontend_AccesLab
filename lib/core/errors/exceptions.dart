// ============================================
// EXCEPCIONES PERSONALIZADAS
// ============================================

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  ApiException({
    required this.message,
    this.statusCode,
    this.data,
  });

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}

class NetworkException implements Exception {
  final String message;

  NetworkException(this.message);

  @override
  String toString() => 'NetworkException: $message';
}

class AuthException implements Exception {
  final String message;

  AuthException(this.message);

  @override
  String toString() => 'AuthException: $message';
}

class ValidationException implements Exception {
  final Map<String, List<String>> errors;

  ValidationException(this.errors);

  String get firstError {
    if (errors.isEmpty) return 'Error de validación';
    final firstKey = errors.keys.first;
    final firstErrorList = errors[firstKey];
    if (firstErrorList == null || firstErrorList.isEmpty) {
      return 'Error de validación';
    }
    return firstErrorList.first;
  }

  @override
  String toString() => 'ValidationException: $errors';
}