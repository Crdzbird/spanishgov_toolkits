part of 'triphase_exception.dart';

/// The service answered, but not with success.
final class TriphaseServiceException extends TriphaseException {
  /// A refusal described by [message].
  const TriphaseServiceException(super.message, {this.statusCode, this.body});

  /// HTTP status, when the transport reported one.
  final int? statusCode;

  /// The response body.
  final String? body;

  @override
  String get label => 'TriphaseServiceException';
}
