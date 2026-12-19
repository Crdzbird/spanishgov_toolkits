import 'package:felectronic_certificates/felectronic_certificates.dart';
import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/apple_platform.dart';

/// The Apple-only import path.
///
/// `isSupported` reads `defaultTargetPlatform`, so each test pins the
/// platform it means instead of depending on the machine running it, and
/// `importAndSelect` is called for real rather than re-implemented here.
void main() {
  late ApplePlatform platform;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    platform = ApplePlatform();
    FelectronicCertificatesPlatform.instance = platform;
  });

  tearDown(() => debugDefaultTargetPlatformOverride = null);

  Uint8List p12(int seed) => Uint8List.fromList([0x30, 0x82, seed]);

  group('platform guard', () {
    test('iOS is supported, and macOS has no implementation', () {
      expect(AppleCertificates.isSupported, isTrue);
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      expect(AppleCertificates.isSupported, isFalse);
    });

    test('Android is refused before anything is imported', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(AppleCertificates.isSupported, isFalse);
      await expectLater(
        AppleCertificates.importAndSelect(p12(1), password: 'pw'),
        throwsUnsupportedError,
      );
    });
  });

  group('empty keychain explanation', () {
    /// This string exists because an empty list reads as a failure. It has to
    /// name the actual cause or it is no better than the blank list.
    test('names configuration profiles as the usual cause', () {
      final text = AppleCertificates.emptyKeychainExplanation;
      expect(text.toLowerCase(), contains('configuration profile'));
      expect(text.toLowerCase(), contains('system keychain'));
      expect(text, contains('.p12'));
    });
  });
}
