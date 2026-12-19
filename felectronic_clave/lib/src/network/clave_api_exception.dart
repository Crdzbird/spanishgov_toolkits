/// {@template clave_api_exception}
/// Thrown when a Cl@ve HTTP request returns a non-2xx status code.
/// {@endtemplate}
class ClaveApiException implements Exception {
  /// Creates a [ClaveApiException] with the given [statusCode] and [body].
  const ClaveApiException(this.statusCode, this.body);

  /// The HTTP status code of the response.
  final int statusCode;

  /// The response body, or the error detail extracted from it.
  ///
  /// This can carry whatever the server chose to send back. Treat it as
  /// diagnostic material rather than something to show a user or write to a
  /// log that leaves the device.
  final String body;

  @override
  String toString() => 'ClaveApiException($statusCode): $body';
}
