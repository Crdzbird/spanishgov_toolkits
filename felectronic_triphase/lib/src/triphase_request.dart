/// A single request to the signing service, for a transport to perform.
final class TriphaseRequest {
  /// Posts [body] to [url].
  const factory TriphaseRequest({required Uri url, required String body}) =
      TriphaseRequest._;

  const TriphaseRequest._({required this.url, required this.body});

  /// Where to post it.
  final Uri url;

  /// The request body. Sent as `text/plain`, which is what the service
  /// expects despite the content being form-shaped.
  final String body;

  /// The content type the service requires.
  static const contentType = 'text/plain';
}
