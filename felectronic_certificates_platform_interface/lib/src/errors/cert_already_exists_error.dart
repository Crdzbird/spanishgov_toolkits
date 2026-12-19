part of 'certificate_error.dart';

/// {@template cert_already_exists_error}
/// A certificate with the same identity already exists in the keychain.
/// {@endtemplate}
final class CertAlreadyExistsError extends CertificateError {
  /// {@macro cert_already_exists_error}
  const CertAlreadyExistsError()
    : super('Certificate already exists in the keychain.');
}
