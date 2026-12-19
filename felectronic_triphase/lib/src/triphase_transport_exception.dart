part of 'triphase_exception.dart';

/// The service could not be reached, or the request failed at the transport.
final class TriphaseTransportException extends TriphaseException {
  /// A transport failure described by [message].
  const TriphaseTransportException(super.message);

  @override
  String get label => 'TriphaseTransportException';
}
