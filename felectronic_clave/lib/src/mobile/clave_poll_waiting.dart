part of 'clave_poll_status.dart';

/// The user hasn't confirmed yet, or could not be asked.
class ClavePollWaiting extends ClavePollStatus {
  /// Creates a waiting status with [elapsedSeconds] since polling started.
  const ClavePollWaiting(this.elapsedSeconds);

  /// Seconds elapsed since polling started.
  final int elapsedSeconds;
}
