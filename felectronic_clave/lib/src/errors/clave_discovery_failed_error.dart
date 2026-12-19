part of 'clave_error.dart';

/// {@template clave_discovery_failed_error}
/// Failed to reach the OpenID Connect discovery endpoint.
/// {@endtemplate}
final class ClaveDiscoveryFailedError extends ClaveError {
  /// {@macro clave_discovery_failed_error}
  const ClaveDiscoveryFailedError([String? message])
    : super(
        message ??
            'Could not reach the identity provider. '
                'Check your network connection.',
      );
}
