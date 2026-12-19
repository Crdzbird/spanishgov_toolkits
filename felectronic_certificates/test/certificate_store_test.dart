import 'dart:typed_data';

import 'package:felectronic_certificates/felectronic_certificates.dart';
import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/mock_certificates_platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockFelectronicCertificatesPlatform mockPlatform;

  final testCertificate = DeviceCertificate(
    serialNumber: 'abc123',
    holderName: 'GARCIA, JUAN',
    issuerName: 'FNMT',
    expirationDate: DateTime(2030),
    usages: const [CertKeyUsage.signing],
    encoded: Uint8List.fromList([1, 2, 3]),
  );

  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(CertSignAlgorithm.sha256rsa);
  });

  setUp(() {
    mockPlatform = MockFelectronicCertificatesPlatform();
    FelectronicCertificatesPlatform.instance = mockPlatform;
  });

  group('felectronic_certificates', () {
    group('getAllCertificates', () {
      test('delegates to platform', () async {
        when(() => mockPlatform.getAllCertificates())
            .thenAnswer((_) async => [testCertificate]);

        final result = await getAllCertificates();

        expect(result, [testCertificate]);
        verify(() => mockPlatform.getAllCertificates()).called(1);
      });
    });

    group('importCertificate', () {
      test('delegates to platform', () async {
        when(
          () => mockPlatform.importCertificate(
            any(),
            password: any(named: 'password'),
            alias: any(named: 'alias'),
          ),
        ).thenAnswer((_) async {});

        await importCertificate(
          Uint8List.fromList([1, 2, 3]),
          password: 'secret',
          alias: 'myAlias',
        );

        verify(
          () => mockPlatform.importCertificate(
            any(),
            password: 'secret',
            alias: 'myAlias',
          ),
        ).called(1);
      });
    });

    group('deleteDefaultCertificate', () {
      test('delegates to platform', () async {
        when(() => mockPlatform.deleteDefaultCertificate())
            .thenAnswer((_) async {});

        await deleteDefaultCertificate();

        verify(() => mockPlatform.deleteDefaultCertificate()).called(1);
      });
    });

    group('deleteCertificateBySerialNumber', () {
      test('delegates to platform', () async {
        when(() => mockPlatform.deleteCertificateBySerialNumber(any()))
            .thenAnswer((_) async {});

        await deleteCertificateBySerialNumber('abc123');

        verify(() => mockPlatform.deleteCertificateBySerialNumber('abc123'))
            .called(1);
      });
    });
  });
}
