import 'package:felectronic_x509/felectronic_x509.dart';
import 'package:test/test.dart';

import 'helpers/test_certificate.dart';

void main() {
  late X509Certificate cert;

  setUpAll(() {
    cert = X509Parser.fromBase64(testCertificateBase64);
  });

  group('X509Parser', () {
    test('parses certificate version (v3)', () {
      expect(cert.version, 3);
    });

    test('parses serial number', () {
      expect(cert.serialNumber, isNotEmpty);
      expect(
        cert.serialNumber,
        matches(RegExp(r'^[0-9A-F]+$')),
      );
    });

    test('parses signature algorithm', () {
      expect(cert.signatureAlgorithm, '1.2.840.113549.1.1.11');
      expect(cert.signatureAlgorithmName, 'SHA256withRSA');
    });

    test('parses issuer distinguished name', () {
      expect(cert.issuer.country, 'ES');
      expect(cert.issuer.organization, 'Test Org');
      expect(cert.issuer.organizationalUnit, 'Test Unit');
      expect(cert.issuer.commonName, 'Test Certificate');
      expect(cert.issuer.serialNumber, '12345678A');
    });

    test('parses subject distinguished name', () {
      expect(cert.subject.country, 'ES');
      expect(cert.subject.organization, 'Test Org');
      expect(cert.subject.organizationalUnit, 'Test Unit');
      expect(cert.subject.commonName, 'Test Certificate');
      expect(cert.subject.serialNumber, '12345678A');
    });

    test('parses validity dates', () {
      expect(cert.notValidBefore, DateTime.utc(2026, 3, 29, 20, 35, 18));
      expect(cert.notValidAfter, DateTime.utc(2036, 3, 26, 20, 35, 18));
    });

    test('parses public key algorithm', () {
      expect(cert.publicKeyAlgorithm, 'RSA');
    });

    test('parses public key size', () {
      expect(cert.publicKeySize, 2048);
    });

    test('parses public key bytes', () {
      expect(cert.publicKeyBytes, isNotEmpty);
    });

    test('detects self-signed certificate', () {
      expect(cert.isSelfSigned, isTrue);
    });

    /// This cert is valid from 2026 to 2036.
    /// The test runs in 2026 so it should be valid.
    test('isCurrentlyValid returns true for valid cert', () {
      expect(cert.isCurrentlyValid, isTrue);
    });

    test('isExpired returns false for valid cert', () {
      expect(cert.isExpired, isFalse);
    });

    test('daysUntilExpiry is positive', () {
      expect(cert.daysUntilExpiry, greaterThan(0));
    });
  });
}
