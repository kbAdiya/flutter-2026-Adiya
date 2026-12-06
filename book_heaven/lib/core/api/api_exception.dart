sealed class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

final class NoConnectionException extends ApiException {
  const NoConnectionException() : super('No internet connection');
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException() : super('Session expired');
}

final class NotFoundException extends ApiException {
  const NotFoundException() : super('Item not found');
}

final class ClientApiException extends ApiException {
  const ClientApiException(this.statusCode)
    : super('Request failed ($statusCode)');
  final int statusCode;
}

final class ServerApiException extends ApiException {
  const ServerApiException(this.statusCode)
    : super('Server unavailable ($statusCode)');
  final int statusCode;
}

final class BadResponseException extends ApiException {
  const BadResponseException(this.field)
    : super('Invalid server response: $field');
  final String field;
}

final class ConfigurationException extends ApiException {
  const ConfigurationException(super.message);
}
