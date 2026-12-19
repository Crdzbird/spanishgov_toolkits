import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/certificate_fixtures.dart';
import '../helpers/derivation_host_api.dart';
import '../helpers/native_message.dart';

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

  group('undecodable certificates', () {
    test('malformed DER yields empty fields and an unknown expiry', () async {
      final cert = await derive(
        DeviceCertificateMessage(
          serialNumber: 'abc123',
          encoded: Uint8List.fromList([1, 2, 3]),
        ),
      );

      expect(cert.serialNumber, 'abc123');
      expect(cert.holderName, isEmpty);
      expect(cert.issuerName, isEmpty);
      expect(cert.usages, isEmpty);
      expect(cert.expirationDate, isNull);
      expect(cert.hasKnownExpiry, isFalse);
      expect(cert.isExpired, isFalse);
      expect(cert.daysUntilExpiry, isNull);
      expect(cert.expiryStatus, 'Expiry unknown');
      expect(cert.isExpiringSoon, isFalse);
    });

    test('empty DER does not throw', () async {
      final cert = await derive(
        DeviceCertificateMessage(serialNumber: 'abc123', encoded: Uint8List(0)),
      );

      expect(cert.holderName, isEmpty);
      expect(cert.expirationDate, isNull);
    });

    test('one malformed certificate does not fail the whole list', () async {
      api.allCertificatesResult = [
        nativeMessage(signingCertDer, serialNumber: 'good'),
        DeviceCertificateMessage(
          serialNumber: 'bad',
          encoded: Uint8List.fromList([0x30, 0x82, 0xFF, 0xFF]),
        ),
      ];

      final result = await platform.getAllCertificates();

      expect(result, hasLength(2));
      expect(result[0].holderName, 'GARCIA GARCIA, JUAN - 12345678Z');
      expect(result[1].holderName, isEmpty);
    });
  });
}
