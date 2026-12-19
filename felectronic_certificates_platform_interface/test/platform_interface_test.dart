import 'dart:typed_data';

import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/certificates_platform_stub.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FelectronicCertificatesPlatformInterface', () {
    late FelectronicCertificatesPlatform platform;

    setUp(() {
      platform = CertificatesPlatformStub();
      FelectronicCertificatesPlatform.instance = platform;
    });

    group('getAllCertificates', () {
      test('returns list of certificates', () async {
        final result = await FelectronicCertificatesPlatform.instance
            .getAllCertificates();
        expect(result, hasLength(1));
        expect(result.first.serialNumber, 'abc123');
      });
    });

    group('getDefaultCertificate', () {
      test('returns a certificate', () async {
        final result = await FelectronicCertificatesPlatform.instance
            .getDefaultCertificate();
        expect(result, isNotNull);
        expect(result!.holderName, 'GARCIA, JUAN');
      });
    });

    group('selectDefaultCertificate', () {
      test('returns a certificate', () async {
        final result = await FelectronicCertificatesPlatform.instance
            .selectDefaultCertificate();
        expect(result, isNotNull);
      });
    });

    group('signWithDefaultCertificate', () {
      test('returns signature bytes', () async {
        final result = await FelectronicCertificatesPlatform.instance
            .signWithDefaultCertificate(Uint8List.fromList([42]));
        expect(result, Uint8List.fromList([10, 20]));
      });
    });

    group('clearDefaultCertificate', () {
      test('completes without error', () async {
        await expectLater(
          FelectronicCertificatesPlatform.instance.clearDefaultCertificate(),
          completes,
        );
      });
    });

    group('importCertificate', () {
      test('completes without error', () async {
        await expectLater(
          FelectronicCertificatesPlatform.instance.importCertificate(
            Uint8List.fromList([1, 2, 3]),
          ),
          completes,
        );
      });
    });

    group('deleteDefaultCertificate', () {
      test('completes without error', () async {
        await expectLater(
          FelectronicCertificatesPlatform.instance.deleteDefaultCertificate(),
          completes,
        );
      });
    });

    group('deleteCertificateBySerialNumber', () {
      test('completes without error', () async {
        await expectLater(
          FelectronicCertificatesPlatform.instance
              .deleteCertificateBySerialNumber('abc123'),
          completes,
        );
      });
    });
  });
}
