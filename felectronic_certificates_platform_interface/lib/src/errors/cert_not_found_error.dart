part of 'certificate_error.dart';

/// {@template cert_not_found_error}
/// The requested certificate was not found.
/// {@endtemplate}
final class CertNotFoundError extends CertificateError {
  /// {@macro cert_not_found_error}
  const CertNotFoundError() : super('Certificate not found.');
}
