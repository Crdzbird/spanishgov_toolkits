import 'dart:typed_data';

import 'package:felectronic_certificates/felectronic_certificates.dart';
import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/mock_certificates_platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockFelectronicCertificatesPlatform mockPlatform;

  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(CertSignAlgorithm.sha256rsa);
  });

  setUp(() {
    mockPlatform = MockFelectronicCertificatesPlatform();
    FelectronicCertificatesPlatform.instance = mockPlatform;
  });

  group('felectronic_certificates', () {
    group('signWithDefaultCertificate', () {
      test('delegates to platform with default algorithm', () async {
        when(
          () => mockPlatform.signWithDefaultCertificate(
            any(),
            algorithm: any(named: 'algorithm'),
          ),
        ).thenAnswer((_) async => Uint8List.fromList([10, 20]));

        final result = await signWithDefaultCertificate(
          Uint8List.fromList([42]),
        );

        expect(result, Uint8List.fromList([10, 20]));
        verify(() => mockPlatform.signWithDefaultCertificate(any())).called(1);
      });

      test('passes custom algorithm', () async {
        when(
          () => mockPlatform.signWithDefaultCertificate(
            any(),
            algorithm: any(named: 'algorithm'),
          ),
        ).thenAnswer((_) async => Uint8List.fromList([10, 20]));

        await signWithDefaultCertificate(
          Uint8List.fromList([42]),
          algorithm: CertSignAlgorithm.sha512ec,
        );

        verify(
          () => mockPlatform.signWithDefaultCertificate(
            any(),
            algorithm: CertSignAlgorithm.sha512ec,
          ),
        ).called(1);
      });
    });
  });
}
