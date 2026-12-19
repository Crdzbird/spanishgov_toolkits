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
    group('getDefaultCertificate', () {
      test('delegates to platform', () async {
        when(() => mockPlatform.getDefaultCertificate())
            .thenAnswer((_) async => testCertificate);

        final result = await getDefaultCertificate();

        expect(result, testCertificate);
        verify(() => mockPlatform.getDefaultCertificate()).called(1);
      });

      test('returns null when none selected', () async {
        when(() => mockPlatform.getDefaultCertificate())
            .thenAnswer((_) async => null);

        final result = await getDefaultCertificate();

        expect(result, isNull);
      });
    });

    group('selectDefaultCertificate', () {
      test('delegates to platform', () async {
        when(() => mockPlatform.selectDefaultCertificate())
            .thenAnswer((_) async => testCertificate);

        final result = await selectDefaultCertificate();

        expect(result, testCertificate);
        verify(() => mockPlatform.selectDefaultCertificate()).called(1);
      });
    });

    group('setDefaultCertificateBySerialNumber', () {
      test('delegates to platform', () async {
        when(() => mockPlatform.setDefaultCertificateBySerialNumber(any()))
            .thenAnswer((_) async {});

        await setDefaultCertificateBySerialNumber('abc123');

        verify(() => mockPlatform.setDefaultCertificateBySerialNumber('abc123'))
            .called(1);
      });
    });

    group('clearDefaultCertificate', () {
      test('delegates to platform', () async {
        when(() => mockPlatform.clearDefaultCertificate())
            .thenAnswer((_) async {});

        await clearDefaultCertificate();

        verify(() => mockPlatform.clearDefaultCertificate()).called(1);
      });
    });
  });
}
