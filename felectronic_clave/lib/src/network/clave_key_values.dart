/// The key/value envelope the Cl@ve Movil notification API speaks.
///
/// Both its requests and its responses carry a `params` list of
/// `{"key":..., "value":...}` pairs rather than a plain object.
abstract final class ClaveKeyValues {
  /// The document (DNI or NIE) being authenticated.
  static const document = 'doc';

  /// The contrast datum: a validity date for a DNI, a support number for a
  /// NIE.
  static const contrast = 'contraste';

  /// The session token returned by the create call, replayed on validation.
  static const mobileToken = 'token_clave_movil';

  /// The code shown to the user so they can confirm they are approving the
  /// request they started, and not somebody else's.
  static const verificationCode = 'cod_verificacion';

  /// Wraps [values] into the `params` envelope.
  static Map<String, Object?> envelope(Map<String, String> values) => {
    'params': [
      for (final entry in values.entries)
        {'key': entry.key, 'value': entry.value},
    ],
  };

  /// Reads [key] out of an envelope, tolerating a flat object too.
  ///
  /// Returns an empty string when the key is absent, which the caller treats
  /// as "the service did not give us one".
  static String read(Map<String, dynamic> response, String key) {
    final flat = response[key];
    if (flat is String) return flat;
    final params = response['params'];
    if (params is List) {
      for (final item in params) {
        if (item is Map && item['key'] == key) {
          final value = item['value'];
          if (value is String) return value;
        }
      }
    }
    return '';
  }
}
