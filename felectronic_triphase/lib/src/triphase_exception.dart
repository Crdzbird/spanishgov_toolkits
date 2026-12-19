part 'triphase_protocol_exception.dart';
part 'triphase_service_exception.dart';
part 'triphase_transport_exception.dart';

/// What went wrong during a three-phase signature.
sealed class TriphaseException implements Exception {
  /// A failure described by [message].
  const TriphaseException(this.message);

  /// What went wrong.
  final String message;

  /// A stable name for this failure, which survives minification.
  String get label;

  @override
  String toString() => '$label: $message';
}
