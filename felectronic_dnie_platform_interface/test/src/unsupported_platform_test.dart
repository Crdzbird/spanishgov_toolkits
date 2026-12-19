import 'package:felectronic_dnie_platform_interface/felectronic_dnie_platform_interface.dart';
import 'package:felectronic_dnie_platform_interface/src/default_platform.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('phones talk to native code, and the rest do not', () {
    for (final platform in TargetPlatform.values) {
      debugDefaultTargetPlatformOverride = platform;
      final isPhone =
          platform == TargetPlatform.android || platform == TargetPlatform.iOS;
      expect(
        defaultDniePlatform(),
        isPhone && !kIsWeb
            ? isA<MethodChannelFelectronicDnie>()
            : isA<UnsupportedFelectronicDnie>(),
      );
    }
  });

  test('without NFC there is none to report, and nothing to stop', () async {
    final platform = UnsupportedFelectronicDnie();
    expect((await platform.checkNfcAvailability()).isAvailable, isFalse);
    await platform.stopSign();
  });

  test('every other operation says why it cannot work', () {
    final platform = UnsupportedFelectronicDnie();
    final data = Uint8List(1);
    for (final operation in [
      platform.probeCard,
      () => platform.sign(data: data, can: '', pin: ''),
      () => platform.signCades(data: data, can: '', pin: ''),
      () => platform.readCertificate(can: '', pin: ''),
      () => platform.readCertificateDetails(can: '', pin: ''),
      () => platform.readPersonalData(can: '', pin: ''),
      () => platform.verifyPin(can: '', pin: ''),
    ]) {
      expect(operation(), throwsA(isA<DnieUnsupportedError>()));
    }
  });
}
