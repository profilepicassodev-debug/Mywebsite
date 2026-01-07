import 'package:equatable/equatable.dart';
import 'exceptions.dart';

abstract class Failure extends Equatable {
  final String message;
  final String? code;
  final StackTrace? stackTrace;

  const Failure({
    this.message = 'An error occurred',
    this.code,
    this.stackTrace,
  });

  @override
  List<Object?> get props => [message, code, stackTrace];

  @override
  String toString() => 'Failure(message: $message, code: $code)';
}

// General failures
class ServerFailure extends Failure {
  const ServerFailure({
    String message = 'Server error occurred',
    String? code,
    StackTrace? stackTrace,
  }) : super(
          message: message,
          code: code,
          stackTrace: stackTrace,
        );
}

class CacheFailure extends Failure {
  const CacheFailure({
    String message = 'Cache error occurred',
    String? code,
    StackTrace? stackTrace,
  }) : super(
          message: message,
          code: code,
          stackTrace: stackTrace,
        );
}

class NetworkFailure extends Failure {
  const NetworkFailure({
    String message = 'No internet connection',
    String? code = 'network_error',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          code: code,
          stackTrace: stackTrace,
        );
}

class ValidationFailure extends Failure {
  final Map<String, List<String>> errors;

  const ValidationFailure({
    this.errors = const {},
    String message = 'Validation failed',
    String? code = 'validation_error',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          code: code,
          stackTrace: stackTrace,
        );

  @override
  List<Object?> get props => [...super.props, errors];
}

// Auth failures
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({
    String message = 'Unauthorized access',
    String? code = 'unauthorized',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          code: code,
          stackTrace: stackTrace,
        );
}

class SessionExpiredFailure extends Failure {
  const SessionExpiredFailure({
    String message = 'Your session has expired. Please log in again.',
    String? code = 'session_expired',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          code: code,
          stackTrace: stackTrace,
        );
}

class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure({
    String message = 'Invalid email or password',
    String? code = 'invalid_credentials',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          code: code,
          stackTrace: stackTrace,
        );
}

class EmailAlreadyInUseFailure extends Failure {
  const EmailAlreadyInUseFailure({
    String message = 'Email is already in use',
    String? code = 'email_in_use',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          code: code,
          stackTrace: stackTrace,
        );
}

class UserDisabledFailure extends Failure {
  const UserDisabledFailure({
    String message = 'This account has been disabled',
    String? code = 'user_disabled',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          code: code,
          stackTrace: stackTrace,
        );
}

class UserNotFoundFailure extends Failure {
  const UserNotFoundFailure({
    String message = 'User not found',
    String? code = 'user_not_found',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          code: code,
          stackTrace: stackTrace,
        );
}

// Feature failures
class FeatureNotAvailableFailure extends Failure {
  const FeatureNotAvailableFailure({
    String message = 'This feature is not available',
    String? code = 'feature_not_available',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          code: code,
          stackTrace: stackTrace,
        );
}

class PermissionDeniedFailure extends Failure {
  const PermissionDeniedFailure({
    String message = 'Permission denied',
    String? code = 'permission_denied',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          code: code,
          stackTrace: stackTrace,
        );
}

// Network failures
class TimeoutFailure extends Failure {
  const TimeoutFailure({
    String message = 'Request timed out',
    String? code = 'timeout',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          code: code,
          stackTrace: stackTrace,
        );
}

class NoInternetFailure extends Failure {
  const NoInternetFailure({
    String message = 'No internet connection',
    String? code = 'no_internet',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          code: code,
          stackTrace: stackTrace,
        );
}

// Platform-specific failures
class PlatformFailure extends Failure {
  const PlatformFailure({
    String message = 'Platform error occurred',
    String? code = 'platform_error',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          code: code,
          stackTrace: stackTrace,
        );
}

// Unknown failures
class UnknownFailure extends Failure {
  const UnknownFailure({
    String message = 'An unknown error occurred',
    String? code = 'unknown_error',
    StackTrace? stackTrace,
  }) : super(
          message: message,
          code: code,
          stackTrace: stackTrace,
        );
}

// Helper function to convert exceptions to failures
Failure mapExceptionToFailure(dynamic exception, [StackTrace? stackTrace]) {
  if (exception is ServerException) {
    return ServerFailure(
      message: exception.message,
      code: exception.statusCode?.toString(),
      stackTrace: stackTrace,
    );
  } else if (exception is CacheException) {
    return CacheFailure(
      message: exception.message,
      stackTrace: stackTrace,
    );
  } else if (exception is FormatException) {
    return ServerFailure(
      message: 'Data format error: ${exception.message}',
      stackTrace: stackTrace,
    );
  } else if (exception is TypeError) {
    return ServerFailure(
      message: 'Type error: ${exception.toString()}',
      stackTrace: stackTrace,
    );
  } else {
    return UnknownFailure(
      message: exception?.toString() ?? 'An unknown error occurred',
      stackTrace: stackTrace,
    );
  }
}
