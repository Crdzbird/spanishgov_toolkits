import 'dart:convert';
import 'dart:typed_data';

import 'package:felectronic_x509/felectronic_x509.dart';
import 'package:test/test.dart';

import 'helpers/test_certificate.dart';

void main() {
  group('X509Parser', () {
    test('throws FormatException on invalid DER', () {
      expect(
        () => X509Parser.fromDer(Uint8List.fromList([0, 1, 2])),
        throwsFormatException,
      );
    });

    test('throws FormatException on empty bytes', () {
      expect(
        () => X509Parser.fromDer(Uint8List(0)),
        throwsFormatException,
      );
    });

    test('throws FormatException on truncated certificate', () {
      final bytes = base64.decode(testCertificateBase64);
      final truncated = Uint8List.sublistView(bytes, 0, 50);
      expect(
        () => X509Parser.fromDer(truncated),
        throwsFormatException,
      );
    });

    test('throws FormatException on invalid PEM', () {
      expect(
        () => X509Parser.fromPem('not a pem'),
        throwsFormatException,
      );
    });

    test('throws FormatException on empty PEM', () {
      expect(
        () => X509Parser.fromPem(
          '-----BEGIN CERTIFICATE----------END CERTIFICATE-----',
        ),
        throwsFormatException,
      );
    });

    test('throws FormatException on invalid base64', () {
      expect(
        () => X509Parser.fromBase64('!!!invalid!!!'),
        throwsFormatException,
      );
    });
  });
}
