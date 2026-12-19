part 'clave_auth_cancelled_error.dart';
part 'clave_discovery_failed_error.dart';
part 'clave_idle_error.dart';
part 'clave_invalid_contrast_error.dart';
part 'clave_refused_error.dart';
part 'clave_request_already_sent_error.dart';
part 'clave_session_expired_error.dart';
part 'clave_unknown_error.dart';

/// {@template clave_error}
/// Sealed hierarchy of errors that can occur during Cl@ve authentication.
/// {@endtemplate}
sealed class ClaveError implements Exception {
  /// {@macro clave_error}
  const ClaveError(this.message);

  /// Human-readable description of the error.
  final String message;

  @override
  String toString() => message;
}
