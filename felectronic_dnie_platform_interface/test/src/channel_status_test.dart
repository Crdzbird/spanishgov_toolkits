import 'package:felectronic_dnie_platform_interface/felectronic_dnie_platform_interface.dart';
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

    test('verifyPin completes without error', () async {
      await platform.verifyPin(can: '123456', pin: 'myPin');
      expect(mockApi.verifyPinCalled, isTrue);
      expect(mockApi.lastVerifyPinCertificateType, 'SIGN');
    });

    test('verifyPin passes AUTH certificate type', () async {
      await platform.verifyPin(
        can: '123456',
        pin: 'myPin',
        certificateType: DnieCertificateType.auth,
      );
      expect(mockApi.lastVerifyPinCertificateType, 'AUTH');
    });

    test('checkNfcAvailability returns NfcStatus', () async {
      mockApi.nfcStatusResult = DnieNfcStatusMessage(
        isAvailable: true,
        isEnabled: true,
      );

      final result = await platform.checkNfcAvailability();
      expect(result.isAvailable, isTrue);
      expect(result.isEnabled, isTrue);
    });

    test('checkNfcAvailability returns disabled NFC', () async {
      mockApi.nfcStatusResult = DnieNfcStatusMessage(
        isAvailable: true,
        isEnabled: false,
      );

      final result = await platform.checkNfcAvailability();
      expect(result.isAvailable, isTrue);
      expect(result.isEnabled, isFalse);
    });
  });
}
