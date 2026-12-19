import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/certificate_fixtures.dart';
import '../helpers/derivation_host_api.dart';
import '../helpers/native_message.dart';

/// Tests the DER-derivation path: the platform message carries only the
/// serial and the alias, and every other field is decoded from `encoded` by
/// `felectronic_x509`.
///
/// Each case runs against a real certificate, and the message never carries a
/// name, date or usage string, so a passing assertion can only mean the
/// value came out of the DER.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MethodChannelFelectronicCertificates platform;
  late DerivationHostApi api;

  setUp(() {
    platform = MethodChannelFelectronicCertificates();
    api = DerivationHostApi();
    platform.api = api;
  });

  Future<DeviceCertificate> derive(DeviceCertificateMessage message) async {
    api.allCertificatesResult = [message];
    final result = await platform.getAllCertificates();
    return result.single;
  }

  group('field derivation from DER', () {
    test('subject CN is decoded, commas preserved', () async {
      final cert = await derive(nativeMessage(signingCertDer));

      expect(cert.holderName, 'GARCIA GARCIA, JUAN - 12345678Z');
    });

    test('issuer CN is decoded', () async {
      final cert = await derive(nativeMessage(signingCertDer));

      expect(cert.issuerName, fixtureIssuerCommonName);
      expect(cert.issuerName, isNot(cert.holderName));
    });

    test('expiry is an exact UTC instant', () async {
      final cert = await derive(nativeMessage(signingCertDer));

      expect(cert.expirationDate, DateTime.utc(2028));
      expect(cert.expirationDate!.isUtc, isTrue);
      expect(cert.hasKnownExpiry, isTrue);
    });

    /// Not re-derived from the DER: felectronic_x509 would render this
    /// certificate's own serial in a different spelling, and the keystore
    /// only answers to its own.
    test('serial number passes through as the keystore key', () async {
      final cert = await derive(nativeMessage(signingCertDer));

      expect(cert.serialNumber, 'b5a1c3');
    });

    test('alias is preserved from keystore attributes', () async {
      final cert = await derive(
        nativeMessage(signingCertDer, alias: 'Mi certificado'),
      );

      expect(cert.alias, 'Mi certificado');
      expect(cert.displayName, 'Mi certificado');
    });

    /// notBefore is UTCTime and notAfter is GeneralizedTime in this
    /// certificate: RFC 5280 4.1.2.5 requires the switch at 2050.
    test('GeneralizedTime notAfter (>= 2050) decodes correctly', () async {
      final cert = await derive(nativeMessage(generalizedTimeCertDer));

      expect(cert.expirationDate, DateTime.utc(2060));
      expect(cert.isExpired, isFalse);
    });

    test('expired certificate is reported as expired', () async {
      final cert = await derive(nativeMessage(expiredCertDer));

      expect(cert.expirationDate, DateTime.utc(2021));
      expect(cert.isExpired, isTrue);
      expect(cert.daysUntilExpiry, isNegative);
      expect(cert.expiryStatus, 'Expired');
    });
  });
}
