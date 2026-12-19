part of 'certificate_error.dart';

/// {@template cert_incorrect_password_error}
/// The password for the PKCS#12 file was incorrect.
/// {@endtemplate}
final class CertIncorrectPasswordError extends CertificateError {
  /// {@macro cert_incorrect_password_error}
  const CertIncorrectPasswordError()
    : super('Incorrect password for the certificate file.');
}
