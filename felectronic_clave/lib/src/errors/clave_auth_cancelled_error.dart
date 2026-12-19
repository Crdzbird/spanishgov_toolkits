part of 'clave_error.dart';

/// {@template clave_auth_cancelled_error}
/// The user cancelled the authentication flow.
/// {@endtemplate}
final class ClaveAuthCancelledError extends ClaveError {
  /// {@macro clave_auth_cancelled_error}
  const ClaveAuthCancelledError()
    : super('Authentication was cancelled by the user.');
}
