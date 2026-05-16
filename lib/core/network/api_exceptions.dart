class ApiException implements Exception {
  final int? statusCode;
  final String message;

  ApiException({this.statusCode, required this.message});

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class UnauthorizedException extends ApiException {
  UnauthorizedException({super.message = 'Unauthorized'})
      : super(statusCode: 401);
}

class NetworkException extends ApiException {
  NetworkException({super.message = 'Network error'})
      : super(statusCode: null);
}
