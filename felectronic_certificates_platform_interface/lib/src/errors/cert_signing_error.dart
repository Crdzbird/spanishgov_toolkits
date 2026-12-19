part of 'certificate_error.dart';

/// {@template cert_signing_error}
/// The signing operation failed.
/// {@endtemplate}
final class CertSigningError extends CertificateError {
  /// {@macro cert_signing_error}
  const CertSigningError() : super('Failed to sign data with the certificate.');
}
