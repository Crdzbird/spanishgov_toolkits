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

    test('sign passes correct arguments and returns SignedData', () async {
      mockApi.signResult = DnieSignedDataMessage(
        signedData: Uint8List.fromList([1, 2, 3]),
        signedDataBase64: 'AQID',
        certificate: 'certData',
      );

      final result = await platform.sign(
        data: Uint8List.fromList([42]),
        can: '123456',
        pin: 'myPin123',
      );

      expect(result.signedDataBase64, 'AQID');
      expect(result.certificate, 'certData');
      expect(mockApi.lastSignCan, '123456');
      expect(mockApi.lastSignPin, 'myPin123');
      expect(mockApi.lastSignCertificateType, 'SIGN');
    });

    test('sign passes AUTH certificate type', () async {
      mockApi.signResult = DnieSignedDataMessage(
        signedData: Uint8List.fromList([1, 2, 3]),
        signedDataBase64: 'AQID',
        certificate: 'certData',
      );

      await platform.sign(
        data: Uint8List.fromList([42]),
        can: '123456',
        pin: 'myPin123',
        certificateType: DnieCertificateType.auth,
      );

      expect(mockApi.lastSignCertificateType, 'AUTH');
    });

    test('sign throws DnieError on PlatformException', () async {
      mockApi.signError = PlatformException(
        code: 'DSDNIeWrongPINException',
        message: '2 retries left',
      );

      expect(
        () => platform.sign(data: Uint8List(1), can: '000000', pin: 'password'),
        throwsA(isA<DnieWrongPinError>()),
      );
    });

    test('stopSign invokes correctly', () async {
      await platform.stopSign();
      expect(mockApi.stopSignCalled, isTrue);
    });
  });
}
