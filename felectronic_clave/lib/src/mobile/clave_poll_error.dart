part of 'clave_poll_status.dart';

/// A terminal error occurred.
class ClavePollError extends ClavePollStatus {
  /// Creates an error status with the [error].
  const ClavePollError(this.error);

  /// The error that caused polling to stop.
  final ClaveError error;
}
