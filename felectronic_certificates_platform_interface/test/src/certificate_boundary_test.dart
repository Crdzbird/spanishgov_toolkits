import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter/services.dart';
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

  group('serial canonicalization at the boundary', () {
    test('setDefaultCertificateBySerialNumber canonicalizes', () async {
      await platform.setDefaultCertificateBySerialNumber('00B5A1C3');

      expect(api.lastSetSerial, 'b5a1c3');
    });

    test('deleteCertificateBySerialNumber canonicalizes', () async {
      await platform.deleteCertificateBySerialNumber('00:B5:A1:C3');

      expect(api.lastDeleteSerial, 'b5a1c3');
    });
  });

  group('CertSignAlgorithm.wire', () {
    test('maps every algorithm to its wire enum', () {
      expect(CertSignAlgorithm.values.map((a) => a.wire).toList(), [
        CertSignAlgorithmMessage.sha256rsa,
        CertSignAlgorithmMessage.sha384rsa,
        CertSignAlgorithmMessage.sha512rsa,
        CertSignAlgorithmMessage.sha256ec,
        CertSignAlgorithmMessage.sha384ec,
        CertSignAlgorithmMessage.sha512ec,
      ]);
    });

    test('signing sends the typed enum, not a string', () async {
      await platform.signWithDefaultCertificate(
        Uint8List.fromList([1, 2, 3]),
        algorithm: CertSignAlgorithm.sha512ec,
      );

      expect(api.lastSignAlgorithm, CertSignAlgorithmMessage.sha512ec);
    });
  });
}
