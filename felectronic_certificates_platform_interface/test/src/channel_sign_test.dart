import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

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

    test('signWithDefaultCertificate passes correct algorithm', () async {
      mockApi.signResult = Uint8List.fromList([10, 20, 30]);

      final result = await platform.signWithDefaultCertificate(
        Uint8List.fromList([42]),
      );
      expect(result, Uint8List.fromList([10, 20, 30]));
      expect(mockApi.lastSignAlgorithm, CertSignAlgorithmMessage.sha256rsa);
    });

    test('signWithCertificate names the certificate canonically', () async {
      mockApi.signResult = Uint8List.fromList([7]);

      final result = await platform.signWithCertificate(
        '00:AB:12',
        Uint8List.fromList([42]),
      );

      expect(result, [7]);
      expect(mockApi.lastSignSerial, 'ab12');
    });

    test('signWithDefaultCertificate passes SHA512EC', () async {
      mockApi.signResult = Uint8List.fromList([10, 20, 30]);

      await platform.signWithDefaultCertificate(
        Uint8List.fromList([42]),
        algorithm: CertSignAlgorithm.sha512ec,
      );
      expect(mockApi.lastSignAlgorithm, CertSignAlgorithmMessage.sha512ec);
    });

    test('signWithDefaultCertificate throws CertSigningError', () async {
      mockApi.signError = PlatformException(
        code: 'SigningError',
        message: 'Failed',
      );

      expect(
        () => platform.signWithDefaultCertificate(Uint8List(1)),
        throwsA(isA<CertSigningError>()),
      );
    });
  });
}
