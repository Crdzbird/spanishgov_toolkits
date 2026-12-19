part of 'triphase_exception.dart';

/// The service's answer did not have the shape the protocol requires.
final class TriphaseProtocolException extends TriphaseException {
  /// A malformed answer described by [message].
  const TriphaseProtocolException(super.message);

  @override
  String get label => 'TriphaseProtocolException';
}
