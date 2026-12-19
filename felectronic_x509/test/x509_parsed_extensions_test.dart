import 'package:felectronic_x509/felectronic_x509.dart';
import 'package:test/test.dart';

import 'helpers/test_certificate.dart';

void main() {
  late X509Certificate cert;

  setUpAll(() {
    cert = X509Parser.fromBase64(testCertificateBase64);
  });

  group('X509Parser', () {
    test('parses key usage extension (critical)', () {
      final ku = cert.keyUsage;
      expect(ku, contains('digitalSignature'));
      expect(ku, contains('nonRepudiation'));
      expect(ku, contains('keyEncipherment'));
    });

    test('parses extended key usage extension', () {
      final eku = cert.extendedKeyUsage;
      expect(eku, contains('clientAuth'));
      expect(eku, contains('emailProtection'));
    });

    test('parses subject alternative names', () {
      final san = cert.subjectAltNames;
      expect(san, contains('test.example.com'));
      expect(san, contains('test@example.com'));
    });

    test('parses basic constraints (not CA)', () {
      expect(cert.isCA, isFalse);
    });

    test('subject key identifier is present', () {
      expect(cert.subjectKeyIdentifier, isNotNull);
      expect(cert.subjectKeyIdentifier, isNotEmpty);
    });

    test('authority key identifier is present', () {
      expect(cert.authorityKeyIdentifier, isNotNull);
    });
  });
}
