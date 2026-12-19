part of 'clave_error.dart';

/// {@template clave_session_expired_error}
/// The Cl@ve Movil session or token has expired.
/// {@endtemplate}
final class ClaveSessionExpiredError extends ClaveError {
  /// {@macro clave_session_expired_error}
  const ClaveSessionExpiredError()
    : super('The session has expired. Please start a new request.');
}
