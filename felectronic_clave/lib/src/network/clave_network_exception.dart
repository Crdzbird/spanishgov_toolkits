/// {@template clave_network_exception}
/// Thrown when a Cl@ve request could not be completed at all — the host was
/// unreachable, the connection failed, or the request timed out.
///
/// Distinct from `ClaveApiException`, which means the server answered and
/// said no.
/// {@endtemplate}
class ClaveNetworkException implements Exception {
  /// Creates a [ClaveNetworkException] describing the transport failure.
  const ClaveNetworkException(this.message);

  /// What went wrong at the transport level.
  final String message;

  @override
  String toString() => 'ClaveNetworkException: $message';
}
