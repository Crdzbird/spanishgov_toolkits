import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/certificate_fixtures.dart';
import '../helpers/derivation_host_api.dart';
import '../helpers/native_message.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MethodChannelFelectronicCertificates platform;
  late DerivationHostApi api;

  setUp(() {
    platform = MethodChannelFelectronicCertificates();
    api = DerivationHostApi();
    platform.api = api;
  });

  Future<DeviceCertificate> derive(DeviceCertificateMessage message) async {
    api.allCertificatesResult = [message];
    final result = await platform.getAllCertificates();
    return result.single;
  }

  group('key usage mapping', () {
    test('nonRepudiation maps to signing, and only signing', () async {
      final cert = await derive(nativeMessage(signingCertDer));

      expect(cert.usages, [CertKeyUsage.signing]);
      expect(cert.canSign, isTrue);
      expect(cert.canAuthenticate, isFalse);
      expect(cert.canEncrypt, isFalse);
    });

    test('digitalSignature maps to authentication, not signing', () async {
      final cert = await derive(nativeMessage(authCertDer));

      expect(cert.usages, [CertKeyUsage.authentication]);
      expect(cert.canAuthenticate, isTrue);
      expect(cert.canSign, isFalse);
    });

    test(
      'keyEncipherment + dataEncipherment collapse to one encryption',
      () async {
        final cert = await derive(nativeMessage(encryptionCertDer));

        expect(cert.usages, [CertKeyUsage.encryption]);
        expect(cert.canEncrypt, isTrue);
      },
    );

    test('both signing bits produce both usages in bit order', () async {
      final cert = await derive(nativeMessage(expiredCertDer));

      expect(cert.usages, [CertKeyUsage.authentication, CertKeyUsage.signing]);
    });

    /// Both native layers previously answered SIGNING + AUTHENTICATION here,
    /// asserting capabilities the certificate never claimed.
    test(
      'absent keyUsage extension does not fabricate signing capability',
      () async {
        final cert = await derive(nativeMessage(noKeyUsageCertDer));

        expect(cert.usages, isEmpty);
        expect(cert.canSign, isFalse);
      },
    );
  });
}
