import 'dart:typed_data';

import 'package:felectronic_dnie_platform_interface/felectronic_dnie_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/dnie_platform_stub.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FelectronicDniePlatformInterface', () {
    late FelectronicDniePlatform platform;

    setUp(() {
      platform = DniePlatformStub();
      FelectronicDniePlatform.instance = platform;
    });

    group('sign', () {
      test('returns SignedData', () async {
        final result = await FelectronicDniePlatform.instance.sign(
          data: Uint8List(1),
          can: '123456',
          pin: 'password',
        );
        expect(result.signedDataBase64, 'AQID');
        expect(result.certificate, 'mockCert');
      });

      test('accepts auth certificate type', () async {
        final result = await FelectronicDniePlatform.instance.sign(
          data: Uint8List(1),
          can: '123456',
          pin: 'password',
          certificateType: DnieCertificateType.auth,
        );
        expect(result.signedDataBase64, 'AQID');
      });
    });

    group('stopSign', () {
      test('completes without error', () async {
        await expectLater(
          FelectronicDniePlatform.instance.stopSign(),
          completes,
        );
      });
    });

    group('readCertificate', () {
      test('returns SignedData', () async {
        final result = await FelectronicDniePlatform.instance.readCertificate(
          can: '654321',
          pin: 'myPin',
        );
        expect(result.certificate, 'mockCert');
      });

      test('accepts auth certificate type', () async {
        final result = await FelectronicDniePlatform.instance.readCertificate(
          can: '654321',
          pin: 'myPin',
          certificateType: DnieCertificateType.auth,
        );
        expect(result.certificate, 'mockCert');
      });
    });

    group('checkNfcAvailability', () {
      test('returns NfcStatus', () async {
        final result = await FelectronicDniePlatform.instance
            .checkNfcAvailability();
        expect(result.isAvailable, isTrue);
        expect(result.isEnabled, isTrue);
      });
    });
  });
}
