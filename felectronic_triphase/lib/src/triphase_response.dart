/// What the transport got back.
final class TriphaseResponse {
  /// An answer with [statusCode] and [body].
  const factory TriphaseResponse({
    required int statusCode,
    required String body,
  }) = TriphaseResponse._;

  const TriphaseResponse._({required this.statusCode, required this.body});

  /// The HTTP status.
  final int statusCode;

  /// The whole body, as text.
  final String body;

  /// Whether the status is a success.
  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}
