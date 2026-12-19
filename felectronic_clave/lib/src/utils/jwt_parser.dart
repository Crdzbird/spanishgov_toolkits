import 'dart:convert';

/// {@template jwt_parser}
/// Lightweight JWT payload parser.
///
/// Decodes the payload segment of a JWT token without
/// performing signature verification. Use only for extracting
/// claims from tokens already validated by the server.
/// {@endtemplate}
abstract final class JwtParser {
  /// Decodes the payload of a JWT [token] and returns it as a map.
  ///
  /// Returns `null` if the token format is invalid.
  static Map<String, dynamic>? parsePayload(String? token) {
    if (token == null) return null;
    final parts = token.split('.');
    if (parts.length != 3) return null;

    try {
      final payload = base64Url.normalize(parts[1]);
      final decoded = utf8.decode(base64Url.decode(payload));
      return jsonDecode(decoded) as Map<String, dynamic>;
    } on Object {
      return null;
    }
  }

  /// Extracts the NIF (preferred_username) from a JWT [token].
  ///
  /// Returns an empty string if the claim is not present.
  static String getNif(String token) {
    final payload = parsePayload(token);
    final name = payload?['preferred_username'];
    return name is String ? name : '';
  }

  /// Whether [token] says it is still valid for longer than [margin].
  ///
  /// `false` if it does not say, as when it is not a JWT.
  static bool isFresh(
    String token, {
    Duration margin = const Duration(seconds: 30),
  }) {
    final expiry = parsePayload(token)?['exp'];
    if (expiry is! num) return false;
    final end = DateTime.fromMillisecondsSinceEpoch(expiry.toInt() * 1000);
    return end.isAfter(DateTime.now().add(margin));
  }
}
