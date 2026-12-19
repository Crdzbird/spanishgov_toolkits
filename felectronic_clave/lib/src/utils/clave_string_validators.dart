import 'package:felectronic_clave/src/utils/clave_validation_error.dart';
import 'package:felectronic_clave/src/utils/document_validator.dart';

/// String extensions for document and contrast validation.
extension ClaveStringValidators on String {
  /// Whether this string is a valid DNI.
  bool get isValidDni => DocumentValidator.isValidDni(this);

  /// Whether this string is a valid NIE.
  bool get isValidNie => DocumentValidator.isValidNie(this);

  /// Whether this string is a valid DNI or NIE.
  bool get isValidDocument => DocumentValidator.isValid(this);

  /// Returns `'DNI'`, `'NIE'`, or `null` if neither.
  String? get documentType {
    if (DocumentValidator.isDni(this)) return 'DNI';
    if (DocumentValidator.isNie(this)) return 'NIE';
    return null;
  }

  /// Whether this string is a valid support number (C/E + 8 digits).
  bool get isValidSupportNumber => DocumentValidator.isValidSupportNumber(this);

  /// Whether this string is a valid contrast date (dd-MM-yyyy).
  bool get isValidContrastDate => DocumentValidator.isValidContrastDate(this);

  /// Returns a [ClaveValidationError] if this is not a valid document,
  /// or `null`.
  ClaveValidationError? validateDocument() {
    final text = trim();
    if (text.isEmpty) return ClaveValidationError.documentRequired;
    if (text.isValidDocument) return null;
    return text.documentType == null
        ? ClaveValidationError.documentInvalidFormat
        : ClaveValidationError.documentInvalidCheckLetter;
  }

  /// Returns a [ClaveValidationError] for contrast, or `null`.
  ///
  /// [isDni] determines whether to validate as date or support number.
  ClaveValidationError? validateContrast({required bool isDni}) {
    final text = trim();
    final (isValid, required, invalid) = isDni
        ? (
            text.isValidContrastDate,
            ClaveValidationError.contrastDateRequired,
            ClaveValidationError.contrastDateInvalid,
          )
        : (
            text.isValidSupportNumber,
            ClaveValidationError.contrastSupportRequired,
            ClaveValidationError.contrastSupportInvalid,
          );
    if (text.isEmpty) return required;
    return isValid ? null : invalid;
  }
}
