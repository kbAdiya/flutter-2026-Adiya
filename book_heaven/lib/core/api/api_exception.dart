import 'dart:developer';

import 'package:flutter/foundation.dart';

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

  factory BadResponseException.invalidField(String field) {
    if (kDebugMode) {
      log('Invalid response field: $field', name: 'api');
    }
    return BadResponseException(field);
  }

  final String field;
}

final class ConfigurationException extends ApiException {
  const ConfigurationException(super.message);
}

String apiErrorMessage(ApiException? error) {
  return switch (error) {
    null => 'Something went wrong.',
    NoConnectionException() => 'Offline. Check your connection.',
    UnauthorizedException() => 'Please sign in again.',
    NotFoundException() => 'This item is no longer available. Go back.',
    ClientApiException(:final message) => message,
    ServerApiException(:final message) => message,
    BadResponseException() => 'Invalid server response.',
    ConfigurationException(:final message) => message,
  };
}

bool canRetryApiError(ApiException? error) {
  return error is NoConnectionException || error is ServerApiException;
}
