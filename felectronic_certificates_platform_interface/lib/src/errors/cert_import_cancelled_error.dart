part of 'certificate_error.dart';

/// {@template cert_import_cancelled_error}
/// The certificate import was cancelled by the user.
/// {@endtemplate}
final class CertImportCancelledError extends CertificateError {
  /// {@macro cert_import_cancelled_error}
  const CertImportCancelledError() : super('Certificate import was cancelled.');
}
