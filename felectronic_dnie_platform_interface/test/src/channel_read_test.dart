import 'package:felectronic_dnie_platform_interface/felectronic_dnie_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/recording_host_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('$MethodChannelFelectronicDnie', () {
    late MethodChannelFelectronicDnie platform;
    late RecordingHostApi mockApi;

    setUp(() {
      platform = MethodChannelFelectronicDnie();
      mockApi = RecordingHostApi();
      platform.api = mockApi;
    });

    test('readCertificate passes correct arguments', () async {
      mockApi.readCertificateResult = DnieSignedDataMessage(
        signedData: Uint8List(0),
        signedDataBase64: '',
        certificate: 'myCert',
      );

      final result = await platform.readCertificate(
        can: '654321',
        pin: 'myPin456',
        timeout: const Duration(seconds: 15),
      );

      expect(result.certificate, 'myCert');
      expect(mockApi.lastReadCertCan, '654321');
      expect(mockApi.lastReadCertPin, 'myPin456');
      expect(mockApi.lastReadCertTimeout, 15);
      expect(mockApi.lastReadCertCertificateType, 'SIGN');
    });

    test('readCertificate passes AUTH certificate type', () async {
      mockApi.readCertificateResult = DnieSignedDataMessage(
        signedData: Uint8List(0),
        signedDataBase64: '',
        certificate: 'myCert',
      );

      await platform.readCertificate(
        can: '654321',
        pin: 'myPin456',
        certificateType: DnieCertificateType.auth,
      );

      expect(mockApi.lastReadCertCertificateType, 'AUTH');
    });

    test('probeCard returns CardProbeResult', () async {
      mockApi.probeCardResult = DnieCardProbeMessage(
        isValidDnie: true,
        atrHex: 'E1F35E11',
        tagId: 'ABCD1234',
      );

      final result = await platform.probeCard();
      expect(result.isValidDnie, isTrue);
      expect(result.atrHex, 'E1F35E11');
      expect(result.tagId, 'ABCD1234');
    });
  });
}
