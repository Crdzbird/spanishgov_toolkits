part of 'clave_error.dart';

/// {@template clave_refused_error}
/// The authentication request was refused (e.g. wrong credentials).
/// {@endtemplate}
final class ClaveRefusedError extends ClaveError {
  /// {@macro clave_refused_error}
  ///
  /// [message] carries the identity provider's own reason when it gave one;
  /// it falls back to a generic description otherwise.
  const ClaveRefusedError([String? message])
    : super(message ?? 'Authentication was refused.');
}
