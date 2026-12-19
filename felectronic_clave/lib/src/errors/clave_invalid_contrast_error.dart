part of 'clave_error.dart';

/// {@template clave_invalid_contrast_error}
/// The contrast data (validity date or support number) is incorrect.
/// {@endtemplate}
final class ClaveInvalidContrastError extends ClaveError {
  /// {@macro clave_invalid_contrast_error}
  const ClaveInvalidContrastError()
    : super('The contrast data provided does not match the document.');
}
