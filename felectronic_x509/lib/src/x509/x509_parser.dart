import 'dart:convert';
import 'dart:typed_data';

import 'package:felectronic_x509/src/x509/x509_certificate.dart';
import 'package:felectronic_x509/src/x509/x509_der.dart';
import 'package:felectronic_x509/src/x509/x509_pem.dart';

/// Parses DER-encoded X.509 certificates into [X509Certificate] objects.
///
/// All methods throw [FormatException] on invalid or malformed input.
abstract final class X509Parser {
  /// Parse DER-encoded bytes into an [X509Certificate].
  static X509Certificate fromDer(Uint8List derBytes) =>
      parseX509Certificate(derBytes);

  /// Parse a PEM-encoded certificate string, the first one if it has several.
  static X509Certificate fromPem(String pem) {
    final base64Der = pemContent(pem);
    if (base64Der.isEmpty) {
      throw const FormatException('PEM string contains no certificate data');
    }
    return fromBase64(base64Der);
  }

  /// Parse a base64-encoded DER string.
  static X509Certificate fromBase64(String base64Der) =>
      fromDer(_decodeBase64(base64Der));

  static Uint8List _decodeBase64(String text) {
    try {
      return base64.decode(text);
    } on FormatException catch (e) {
      throw FormatException('Invalid base64 encoding: ${e.message}');
    }
  }
}
