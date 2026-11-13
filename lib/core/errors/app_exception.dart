/// Every failure surfaced to the UI is an [AppException] with a message that
/// is safe to show to the user.
sealed class AppException implements Exception {
  const AppException(this.message, {this.code});

  final String message;

  /// Optional machine-readable code from the backend (e.g. `OTP_EXPIRED`).
  final String? code;

  /// Converts any thrown object into an [AppException].
  static AppException from(Object error) {
    if (error is AppException) return error;
    return const UnknownException();
  }

  @override
  String toString() => '$runtimeType($message)';
}

final class NetworkException extends AppException {
  const NetworkException([
    super.message = "You're offline. Check your internet connection and try again.",
  ]);
}

final class RequestTimeoutException extends AppException {
  const RequestTimeoutException([
    super.message = 'The server is taking too long to respond. Please try again.',
  ]);
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException([
    super.message = 'Your session has expired. Please log in again.',
    String? code,
  ]) : super(code: code);
}

final class ForbiddenException extends AppException {
  const ForbiddenException([
    super.message = "You don't have permission to do that.",
    String? code,
  ]) : super(code: code);
}

final class NotFoundException extends AppException {
  const NotFoundException([
    super.message = "We couldn't find what you were looking for.",
    String? code,
  ]) : super(code: code);
}

final class ConflictException extends AppException {
  const ConflictException([
    super.message = 'This item was already updated. Refresh and try again.',
    String? code,
  ]) : super(code: code);
}

final class ValidationException extends AppException {
  const ValidationException([
    super.message = 'Please check the details and try again.',
    this.fieldErrors = const {},
    String? code,
  ]) : super(code: code);

  /// Field name -> error message, as returned by the backend.
  final Map<String, String> fieldErrors;
}

/// The feature exists in the app but the connected backend does not offer it
/// yet (for example parking before the server ships its parking APIs).
final class FeatureUnavailableException extends AppException {
  const FeatureUnavailableException([
    super.message = "This feature isn't enabled on your society's server yet.",
  ]);
}

final class ServerException extends AppException {
  const ServerException([
    super.message = 'Something went wrong on our side. Please try again shortly.',
  ]);
}

final class UnknownException extends AppException {
  const UnknownException([
    super.message = 'Something went wrong. Please try again.',
  ]);
}
