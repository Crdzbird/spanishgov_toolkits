part of 'clave_error.dart';

/// {@template clave_idle_error}
/// The Cl@ve Movil validation is still pending (user hasn't confirmed yet).
///
/// This is not a terminal error — the caller should keep polling.
/// {@endtemplate}
final class ClaveIdleError extends ClaveError {
  /// {@macro clave_idle_error}
  const ClaveIdleError()
    : super('Waiting for user confirmation on the Cl@ve app.');
}
