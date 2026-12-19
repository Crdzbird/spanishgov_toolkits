import 'package:flutter/services.dart';

part 'cert_already_exists_error.dart';
part 'cert_import_cancelled_error.dart';
part 'cert_incorrect_password_error.dart';
part 'cert_not_found_error.dart';
part 'cert_not_selected_error.dart';
part 'cert_signing_error.dart';
part 'cert_unknown_error.dart';

/// {@template certificate_error}
/// Sealed hierarchy of errors that can occur during device certificate
/// operations.
/// {@endtemplate}
sealed class CertificateError implements Exception {
  /// {@macro certificate_error}
  const CertificateError(this.message);

  /// Maps a [PlatformException] from the native side to a typed
  /// [CertificateError].
  ///
  /// The native plugins use consistent error codes across Android and iOS.
  factory CertificateError.fromPlatformException(PlatformException exception) {
    return switch (exception.code) {
      'NotSelectedCertificate' => const CertNotSelectedError(),
      'AddCertificateCanceled' => const CertImportCancelledError(),
      'IncorrectPassword' => const CertIncorrectPasswordError(),
      'CertificateInKeyChain' => const CertAlreadyExistsError(),
      'SigningError' => const CertSigningError(),
      'CertificateNotFound' => const CertNotFoundError(),
      _ => CertUnknownError(
        exception.message ?? 'Unknown error: ${exception.code}',
      ),
    };
  }

  /// Human-readable description of the error.
  final String message;

  @override
  String toString() => '${_typeName(this)}: $message';

  static String _typeName(CertificateError error) => switch (error) {
    CertNotSelectedError() => 'CertNotSelectedError',
    CertImportCancelledError() => 'CertImportCancelledError',
    CertIncorrectPasswordError() => 'CertIncorrectPasswordError',
    CertAlreadyExistsError() => 'CertAlreadyExistsError',
    CertSigningError() => 'CertSigningError',
    CertNotFoundError() => 'CertNotFoundError',
    CertUnknownError() => 'CertUnknownError',
  };
}
