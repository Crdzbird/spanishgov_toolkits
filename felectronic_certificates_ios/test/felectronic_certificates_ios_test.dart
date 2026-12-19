import 'package:felectronic_certificates_ios/felectronic_certificates_ios.dart';
import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('can be registered', () {
    FelectronicCertificatesIOS.registerWith();
    expect(
      FelectronicCertificatesPlatform.instance,
      isA<FelectronicCertificatesIOS>(),
    );
  });

  test('uses the shared Pigeon implementation', () {
    expect(
      FelectronicCertificatesIOS(),
      isA<MethodChannelFelectronicCertificates>(),
    );
  });
}
