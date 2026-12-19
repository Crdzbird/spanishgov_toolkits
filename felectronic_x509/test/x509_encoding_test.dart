import 'dart:convert';
import 'dart:typed_data';

import 'package:felectronic_x509/felectronic_x509.dart';
import 'package:test/test.dart';

import 'helpers/test_certificate.dart';

void main() {
  late X509Certificate cert;

  setUpAll(() {
    cert = X509Parser.fromBase64(testCertificateBase64);
  });

  group('X509Parser', () {
    test('signature bytes are not empty', () {
      expect(cert.signatureBytes, isNotEmpty);
    });

    test('TBS certificate bytes are not empty', () {
      expect(cert.tbsCertificateBytes, isNotEmpty);
    });

    test('DER encoded bytes are available', () {
      expect(cert.derEncoded, isNotEmpty);
      expect(
        cert.derEncoded,
        equals(base64.decode(testCertificateBase64)),
      );
    });

    test('PEM encoding round-trips correctly', () {
      final pem = cert.pem;
      expect(pem, startsWith('-----BEGIN CERTIFICATE-----'));
      expect(pem, endsWith('-----END CERTIFICATE-----'));

      final reparsed = X509Parser.fromPem(pem);
      expect(reparsed.subject.commonName, cert.subject.commonName);
      expect(reparsed.serialNumber, cert.serialNumber);
      expect(reparsed.signatureAlgorithm, cert.signatureAlgorithm);
    });

    test('fromBase64 works', () {
      final parsed = X509Parser.fromBase64(testCertificateBase64);
      expect(parsed.subject.commonName, 'Test Certificate');
    });

    test('fromDer works', () {
      final bytes = base64.decode(testCertificateBase64);
      final parsed = X509Parser.fromDer(Uint8List.fromList(bytes));
      expect(parsed.subject.commonName, 'Test Certificate');
    });
  });
}
