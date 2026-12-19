import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/derivation_host_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MethodChannelFelectronicCertificates platform;
  late DerivationHostApi api;

  setUp(() {
    platform = MethodChannelFelectronicCertificates();
    api = DerivationHostApi();
    platform.api = api;
  });

  group('CertKeyUsage.fromX509Flags', () {
    test('maps the modelled flags', () {
      expect(CertKeyUsage.fromX509Flags(['digitalSignature']), [
        CertKeyUsage.authentication,
      ]);
      expect(CertKeyUsage.fromX509Flags(['nonRepudiation']), [
        CertKeyUsage.signing,
      ]);
      expect(CertKeyUsage.fromX509Flags(['keyEncipherment']), [
        CertKeyUsage.encryption,
      ]);
      expect(CertKeyUsage.fromX509Flags(['dataEncipherment']), [
        CertKeyUsage.encryption,
      ]);
    });

    test('ignores flags outside the model', () {
      expect(
        CertKeyUsage.fromX509Flags([
          'keyAgreement',
          'keyCertSign',
          'cRLSign',
          'encipherOnly',
          'decipherOnly',
        ]),
        isEmpty,
      );
    });

    test('collapses duplicates, preserving first-seen order', () {
      expect(
        CertKeyUsage.fromX509Flags([
          'keyEncipherment',
          'dataEncipherment',
          'nonRepudiation',
          'nonRepudiation',
        ]),
        [CertKeyUsage.encryption, CertKeyUsage.signing],
      );
    });

    test('empty input yields empty output', () {
      expect(CertKeyUsage.fromX509Flags([]), isEmpty);
    });
  });
}
