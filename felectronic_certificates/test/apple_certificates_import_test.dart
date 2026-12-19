import 'package:felectronic_certificates/felectronic_certificates.dart';
import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/apple_platform.dart';

void main() {
  late ApplePlatform platform;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    platform = ApplePlatform();
    FelectronicCertificatesPlatform.instance = platform;
  });

  tearDown(() => debugDefaultTargetPlatformOverride = null);

  Uint8List p12(int seed) => Uint8List.fromList([0x30, 0x82, seed]);

  group('composition', () {
    test('an imported certificate becomes the default', () async {
      final session = await AppleCertificates.importAndSelect(
        p12(1),
        password: 'pw',
      );
      expect(session.certificate.serialNumber, platform.defaultSerial);
    });

    /// An empty password and no password are different things to the Security
    /// framework, and importAndSelect normalises '' to null before the call.
    test('an empty password is normalised away', () async {
      await AppleCertificates.importAndSelect(p12(1), password: '');
      expect(platform.lastPassword, isNull);
    });

    test('a real password is passed through', () async {
      await AppleCertificates.importAndSelect(p12(1), password: 'secret');
      expect(platform.lastPassword, 'secret');
    });

    /// The identity that was not present beforehand is the one selected, even
    /// when the keychain already held others.
    test('the newly imported certificate is the one selected', () async {
      await AppleCertificates.importAndSelect(p12(1), alias: 'first.p12');
      final second = await AppleCertificates.importAndSelect(
        p12(2),
        alias: 'second.p12',
      );
      expect(second.certificate.alias, 'second.p12');
      expect(platform.defaultSerial, second.certificate.serialNumber);
    });

    /// Re-importing the same certificate adds nothing new, so "the one that
    /// was not there before" finds nothing and the fallbacks have to hold.
    test('re-importing the same certificate still resolves', () async {
      await AppleCertificates.importAndSelect(p12(1), alias: 'a.p12');
      final firstCount = platform.certificates.length;

      platform.duplicateNext = true;
      final again = await AppleCertificates.importAndSelect(
        p12(1),
        alias: 'a.p12',
      );

      expect(platform.certificates, hasLength(firstCount));
      expect(
        again.certificate.alias,
        'a.p12',
        reason: 'a duplicate import must resolve by alias, not dead-end',
      );
    });

    /// An import that reports success but leaves nothing behind is a real
    /// failure, not an empty result to be shrugged off.
    test('an import that stores nothing is an error', () async {
      platform.duplicateNext = true;
      await expectLater(
        AppleCertificates.importAndSelect(p12(1)),
        throwsA(isA<CertNotFoundError>()),
      );
    });
  });
}
