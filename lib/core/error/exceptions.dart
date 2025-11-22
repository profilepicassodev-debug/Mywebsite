import 'package:equatable/equatable.dart';

abstract class AppException implements Exception {
  final String message;
  final int? statusCode;
  final StackTrace? stackTrace;

  const AppException({
    required this.message,
    this.statusCode,
    this.stackTrace,
  });

  @override
  String toString() => 'AppException(message: $message, statusCode: $statusCode)';
}

// Server exceptions (400-599)
class ServerException extends AppException {
  const ServerException({
    String message = 'Server error occurred',
    int? statusCode,
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: statusCode,
          stackTrace: stackTrace,
        );
}

class BadRequestException extends ServerException {
  const BadRequestException({
    String message = 'Bad request',
    int statusCode = 400,
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: statusCode,
          stackTrace: stackTrace,
        );
}

class UnauthorizedException extends ServerException {
  const UnauthorizedException({
    String message = 'Unauthorized',
    int statusCode = 401,
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: statusCode,
          stackTrace: stackTrace,
        );
}

class ForbiddenException extends ServerException {
  const ForbiddenException({
    String message = 'Forbidden',
    int statusCode = 403,
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: statusCode,
          stackTrace: stackTrace,
        );
}

class NotFoundException extends ServerException {
  const NotFoundException({
    String message = 'Resource not found',
    int statusCode = 404,
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: statusCode,
          stackTrace: stackTrace,
        );
}

class ConflictException extends ServerException {
  const ConflictException({
    String message = 'Conflict occurred',
    int statusCode = 409,
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: statusCode,
          stackTrace: stackTrace,
        );
}

class UnprocessableEntityException extends ServerException {
  final Map<String, dynamic>? errors;

  const UnprocessableEntityException({
    String message = 'Validation failed',
    int statusCode = 422,
    this.errors,
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: statusCode,
          stackTrace: stackTrace,
        );

  @override
  String toString() => 'UnprocessableEntityException(message: $message, statusCode: $statusCode, errors: $errors)';
}

class TooManyRequestsException extends ServerException {
  final Duration? retryAfter;

  const TooManyRequestsException({
    String message = 'Too many requests',
    int statusCode = 429,
    this.retryAfter,
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: statusCode,
          stackTrace: stackTrace,
        );

  @override
  String toString() => 'TooManyRequestsException(message: $message, statusCode: $statusCode, retryAfter: $retryAfter)';
}

class InternalServerErrorException extends ServerException {
  const InternalServerErrorException({
    String message = 'Internal server error',
    int statusCode = 500,
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: statusCode,
          stackTrace: stackTrace,
        );
}

class ServiceUnavailableException extends ServerException {
  const ServiceUnavailableException({
    String message = 'Service unavailable',
    int statusCode = 503,
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: statusCode,
          stackTrace: stackTrace,
        );
}

// Local exceptions (1000-1999)
class LocalException extends AppException {
  const LocalException({
    required String message,
    int statusCode = 1000,
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: statusCode,
          stackTrace: stackTrace,
        );
}

class CacheException extends LocalException {
  const CacheException({
    String message = 'Cache error occurred',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: 1001,
          stackTrace: stackTrace,
        );
}

class DatabaseException extends LocalException {
  const DatabaseException({
    String message = 'Database error occurred',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: 1002,
          stackTrace: stackTrace,
        );
}

class FileSystemException extends LocalException {
  const FileSystemException({
    String message = 'File system error occurred',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: 1003,
          stackTrace: stackTrace,
        );
}

// Network exceptions (2000-2999)
class NetworkException extends AppException {
  const NetworkException({
    required String message,
    int statusCode = 2000,
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: statusCode,
          stackTrace: stackTrace,
        );
}

class NoInternetException extends NetworkException {
  const NoInternetException({
    String message = 'No internet connection',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: 2001,
          stackTrace: stackTrace,
        );
}

class TimeoutException extends NetworkException {
  const TimeoutException({
    String message = 'Request timed out',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: 2002,
          stackTrace: stackTrace,
        );
}

class SocketException extends NetworkException {
  const SocketException({
    String message = 'Socket error occurred',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: 2003,
          stackTrace: stackTrace,
        );
}

// Platform exceptions (3000-3999)
class PlatformException extends AppException {
  const PlatformException({
    required String message,
    int statusCode = 3000,
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: statusCode,
          stackTrace: stackTrace,
        );
}

class PermissionDeniedException extends PlatformException {
  const PermissionDeniedException({
    String message = 'Permission denied',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: 3001,
          stackTrace: stackTrace,
        );
}

class FeatureNotAvailableException extends PlatformException {
  const FeatureNotAvailableException({
    String message = 'Feature not available',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: 3002,
          stackTrace: stackTrace,
        );
}

// Authentication exceptions (4000-4999)
class AuthException extends AppException {
  const AuthException({
    required String message,
    int statusCode = 4000,
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: statusCode,
          stackTrace: stackTrace,
        );
}

class InvalidCredentialsException extends AuthException {
  const InvalidCredentialsException({
    String message = 'Invalid credentials',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: 4001,
          stackTrace: stackTrace,
        );
}

class UserNotFoundException extends AuthException {
  const UserNotFoundException({
    String message = 'User not found',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: 4002,
          stackTrace: stackTrace,
        );
}

class EmailAlreadyInUseException extends AuthException {
  const EmailAlreadyInUseException({
    String message = 'Email already in use',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: 4003,
          stackTrace: stackTrace,
        );
}

class UserDisabledException extends AuthException {
  const UserDisabledException({
    String message = 'User account is disabled',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: 4004,
          stackTrace: stackTrace,
        );
}

class InvalidTokenException extends AuthException {
  const InvalidTokenException({
    String message = 'Invalid or expired token',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: 4005,
          stackTrace: stackTrace,
        );
}

class SessionExpiredException extends AuthException {
  const SessionExpiredException({
    String message = 'Session expired',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          statusCode: 4006,
          stackTrace: stackTrace,
        );
}

// Helper function to create appropriate exception from status code
AppException createExceptionFromStatusCode(
  int statusCode, {
  String? message,
  Map<String, dynamic>? data,
  StackTrace? stackTrace,
}) {
  final errorMessage = message ?? 'An error occurred';
  
  switch (statusCode) {
    case 400:
      return BadRequestException(
        message: errorMessage,
        stackTrace: stackTrace,
      );
    case 401:
      return UnauthorizedException(
        message: errorMessage,
        stackTrace: stackTrace,
      );
    case 403:
      return ForbiddenException(
        message: errorMessage,
        stackTrace: stackTrace,
      );
    case 404:
      return NotFoundException(
        message: errorMessage,
        stackTrace: stackTrace,
      );
    case 409:
      return ConflictException(
        message: errorMessage,
        stackTrace: stackTrace,
      );
    case 422:
      return UnprocessableEntityException(
        message: errorMessage,
        errors: data?['errors'],
        stackTrace: stackTrace,
      );
    case 429:
      return TooManyRequestsException(
        message: errorMessage,
        retryAfter: data?['retry_after'] != null
            ? Duration(seconds: data!['retry_after'] as int)
            : null,
        stackTrace: stackTrace,
      );
    case 500:
      return InternalServerErrorException(
        message: errorMessage,
        stackTrace: stackTrace,
      );
    case 503:
      return ServiceUnavailableException(
        message: errorMessage,
        stackTrace: stackTrace,
      );
    default:
      return ServerException(
        message: errorMessage,
        statusCode: statusCode,
        stackTrace: stackTrace,
      );
  }
}
