import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/certificate_fixtures.dart';
import '../helpers/recording_host_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('$MethodChannelFelectronicCertificates', () {
    late MethodChannelFelectronicCertificates platform;
    late RecordingHostApi mockApi;

    setUp(() {
      platform = MethodChannelFelectronicCertificates();
      mockApi = RecordingHostApi();
      platform.api = mockApi;
    });

    test('getAllCertificates returns list of DeviceCertificate', () async {
      mockApi.allCertificatesResult = [
        DeviceCertificateMessage(
          serialNumber: 'abc123',
          encoded: expiredCertDer,
        ),
      ];

      final result = await platform.getAllCertificates();
      expect(result, hasLength(1));
      expect(result.first.serialNumber, 'abc123');
      expect(result.first.holderName, 'CADUCADO - GARCIA GARCIA, JUAN');
      expect(result.first.expirationDate, DateTime.utc(2021));
      expect(result.first.usages, [
        CertKeyUsage.authentication,
        CertKeyUsage.signing,
      ]);
    });

    test('getAllCertificates filters out null entries', () async {
      mockApi.allCertificatesResult = [
        DeviceCertificateMessage(
          serialNumber: 'abc123',
          encoded: signingCertDer,
        ),
        null,
      ];

      final result = await platform.getAllCertificates();
      expect(result, hasLength(1));
    });

    test('getDefaultCertificate returns certificate', () async {
      mockApi.defaultCertificateResult = DeviceCertificateMessage(
        serialNumber: 'def456',
        alias: 'My Cert',
        encoded: authCertDer,
      );

      final result = await platform.getDefaultCertificate();
      expect(result, isNotNull);
      expect(result!.serialNumber, 'def456');
      expect(result.alias, 'My Cert');
      expect(result.usages, [CertKeyUsage.authentication]);
    });

    test('getDefaultCertificate returns null when none selected', () async {
      mockApi.defaultCertificateResult = null;

      final result = await platform.getDefaultCertificate();
      expect(result, isNull);
    });

    test('selectDefaultCertificate returns certificate', () async {
      mockApi.selectCertificateResult = DeviceCertificateMessage(
        serialNumber: 'ghi789',
        encoded: encryptionCertDer,
      );

      final result = await platform.selectDefaultCertificate();
      expect(result, isNotNull);
      expect(result!.usages, [CertKeyUsage.encryption]);
    });
  });
}
