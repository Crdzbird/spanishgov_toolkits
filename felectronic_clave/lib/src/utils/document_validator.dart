/// {@template document_validator}
/// Utility class for validating Spanish identity documents (DNI and NIE).
/// {@endtemplate}
abstract final class DocumentValidator {
  static const _validLetters = 'TRWAGMYFPDXBNJZSQVHLCKE';

  static final _dniPattern = RegExp(r'^\d{8}[A-Z]$');
  static final _niePattern = RegExp(r'^[XYZ]\d{7}[A-Z]$');
  static final _supportNumberPattern = RegExp(r'^[CE]\d{8}$');

  /// Returns `true` if [document] matches the DNI format (8 digits + letter).
  static bool isDni(String document) => _dniPattern.hasMatch(document);

  /// Returns `true` if [document] matches the NIE format (X, Y or Z, then 7
  /// digits and a letter).
  static bool isNie(String document) => _niePattern.hasMatch(document);

  /// Validates a DNI using the modulo-23 letter check.
  static bool isValidDni(String dni) {
    if (!isDni(dni)) return false;
    final number = int.parse(dni.substring(0, 8));
    final letter = dni[8];
    return _validLetters[number % 23] == letter;
  }

  /// Validates a NIE using the modulo-23 letter check.
  ///
  /// The leading letter is mapped: X is 0, Y is 1 and Z is 2.
  static bool isValidNie(String nie) {
    if (!isNie(nie)) return false;
    final prefix = 'XYZ'.indexOf(nie[0]);
    final number = int.parse('$prefix${nie.substring(1, 8)}');
    final letter = nie[8];
    return _validLetters[number % 23] == letter;
  }

  /// Validates either a DNI or NIE.
  static bool isValid(String document) =>
      isValidDni(document) || isValidNie(document);

  /// Validates a NIE support number (C or E + 8 digits).
  static bool isValidSupportNumber(String supportNumber) =>
      _supportNumberPattern.hasMatch(supportNumber);

  static final _contrastDatePattern = RegExp(r'^\d{2}-\d{2}-\d{4}$');

  /// Validates a contrast date string in `dd-MM-yyyy` format.
  static bool isValidContrastDate(String date) {
    if (!_contrastDatePattern.hasMatch(date)) return false;
    final [day, month, year] = date.split('-').map(int.parse).toList();
    final parsed = DateTime.utc(year, month, day);
    final exists = parsed.day == day && parsed.month == month;
    return exists && year >= 1900 && year <= 2100;
  }

  /// Returns the expected contrast type for a document.
  /// `'date'` for DNI (validity date), `'support'` for NIE (support number).
  static String? contrastTypeFor(String document) {
    if (isDni(document)) return 'date';
    if (isNie(document)) return 'support';
    return null;
  }
}
