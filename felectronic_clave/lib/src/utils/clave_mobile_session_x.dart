import 'package:felectronic_clave/src/models/clave_mobile_session.dart';

/// Convenience extensions on [ClaveMobileSession].
extension ClaveMobileSessionX on ClaveMobileSession {
  /// Whether this session has an active token for polling.
  bool get isActive => token.isNotEmpty;

  /// The verification code zero-padded to 6 digits for display.
  String get displayCode => verificationCode.padLeft(6, '0');
}
