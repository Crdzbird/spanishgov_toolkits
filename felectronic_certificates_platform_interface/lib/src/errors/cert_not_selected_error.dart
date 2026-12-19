part of 'certificate_error.dart';

/// {@template cert_not_selected_error}
/// No default certificate has been selected.
/// {@endtemplate}
final class CertNotSelectedError extends CertificateError {
  /// {@macro cert_not_selected_error}
  const CertNotSelectedError()
    : super('No certificate is currently selected as default.');
}
