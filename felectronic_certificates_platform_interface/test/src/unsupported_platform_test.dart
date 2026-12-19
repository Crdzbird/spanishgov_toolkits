import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:felectronic_certificates_platform_interface/src/default_platform.dart';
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
        defaultCertificatesPlatform(),
        isPhone && !kIsWeb
            ? isA<MethodChannelFelectronicCertificates>()
            : isA<UnsupportedFelectronicCertificates>(),
      );
    }
  });

  test('every operation is a CertificateError where there is none', () {
    final platform = UnsupportedFelectronicCertificates();
    final data = Uint8List(1);
    for (final operation in [
      platform.getAllCertificates,
      platform.getDefaultCertificate,
      platform.selectDefaultCertificate,
      () => platform.setDefaultCertificateBySerialNumber('1'),
      platform.clearDefaultCertificate,
      () => platform.signWithDefaultCertificate(data),
      () => platform.signWithCertificate('1', data),
      () => platform.importCertificate(data),
      platform.deleteDefaultCertificate,
      () => platform.deleteCertificateBySerialNumber('1'),
    ]) {
      expect(operation(), throwsA(isA<CertificateError>()));
    }
  });
}
