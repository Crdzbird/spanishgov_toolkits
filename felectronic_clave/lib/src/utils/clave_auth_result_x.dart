import 'package:felectronic_clave/src/models/clave_auth_result.dart';

/// Convenience extensions on [ClaveAuthResult].
extension ClaveAuthResultX on ClaveAuthResult {
  /// Whether a refresh token is available.
  bool get hasRefreshToken => refreshToken?.isNotEmpty ?? false;

  /// When the access token expires, or `null` if the server did not say.
  ///
  /// Without [ClaveAuthResult.issuedAt] it is counted from now.
  DateTime? get expiresAt => switch (expiresIn) {
    final int seconds => (issuedAt ?? DateTime.now()).add(
      Duration(seconds: seconds),
    ),
    null => null,
  };

  /// Whether the access token has expired.
  bool get isTokenExpired {
    final end = expiresAt;
    return end != null && !end.isAfter(DateTime.now());
  }
}
