import 'package:felectronic_certificates_android/felectronic_certificates_android.dart';
import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('can be registered', () {
    FelectronicCertificatesAndroid.registerWith();
    expect(
      FelectronicCertificatesPlatform.instance,
      isA<FelectronicCertificatesAndroid>(),
    );
  });

  test('uses the shared Pigeon implementation', () {
    expect(
      FelectronicCertificatesAndroid(),
      isA<MethodChannelFelectronicCertificates>(),
    );
  });
}
