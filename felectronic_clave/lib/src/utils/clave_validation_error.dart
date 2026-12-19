/// {@template clave_validation_error}
/// Validation errors for Cl@ve document and contrast input.
/// {@endtemplate}
enum ClaveValidationError {
  /// Document field is empty.
  documentRequired('Document number is required.'),

  /// Document does not match DNI or NIE format.
  documentInvalidFormat('Enter a valid DNI or NIE.'),

  /// Document format is correct but the check letter is wrong.
  documentInvalidCheckLetter('Check letter is incorrect.'),

  /// Validity date field is empty.
  contrastDateRequired('Validity date is required.'),

  /// Validity date does not match dd-MM-yyyy format.
  contrastDateInvalid('Enter a valid date (dd-MM-yyyy).'),

  /// Support number field is empty.
  contrastSupportRequired('Support number is required.'),

  /// Support number does not match C/E + 8 digits format.
  contrastSupportInvalid('Enter a valid support number (C/E + 8 digits).');

  /// {@macro clave_validation_error}
  const ClaveValidationError(this.message);

  /// Human-readable error message.
  final String message;

  @override
  String toString() => message;
}
