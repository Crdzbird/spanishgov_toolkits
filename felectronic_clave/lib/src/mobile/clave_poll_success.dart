part of 'clave_poll_status.dart';

/// Authentication succeeded.
class ClavePollSuccess extends ClavePollStatus {
  /// Creates a success status with the [result].
  const ClavePollSuccess(this.result);

  /// The authentication result.
  final ClaveAuthResult result;
}
