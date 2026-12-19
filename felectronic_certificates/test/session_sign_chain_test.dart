import 'dart:convert';
import 'dart:typed_data';

import 'package:felectronic_certificates/felectronic_certificates.dart';
import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/signing_platform.dart';
import 'helpers/signing_service.dart';

void main() {
  group('CertificateSession.sign', () {
    late SigningPlatform platform;

    setUp(() {
      platform = SigningPlatform();
      FelectronicCertificatesPlatform.instance = platform;
    });

    Future<CertificateSession> session() async =>
        (await CertificateSession.fromDefault())!;

    /// The certificate must reach the service, or it cannot build the envelope.
    test('the certificate is sent, base64 encoded', () async {
      final bodies = <String>[];
      final transport = signingService(bodies: bodies);

      await (await session()).sign(
        Uint8List.fromList([1]),
        format: SignatureFormat.cades,
        transport: transport,
      );

      final encoded = base64.encode(SigningPlatform.certificateDer);
      expect(
        encoded,
        anyOf(contains('+'), contains('/')),
        reason: 'the fixture must be able to detect the rewrite',
      );
      expect(
        bodies[0],
        contains('cert=${TriphaseCodec.toUrlSafe(encoded)}'),
        reason: 'the certificate must reach the service url-safe',
      );
    });

    /// Android sends every certificate it has, comma-separated. A service
    /// that does not already hold the issuer needs the intermediates to
    /// validate, and would reject a lone leaf.
    test('the whole chain is sent, comma-separated and leaf first', () async {
      final bodies = <String>[];
      final transport = signingService(bodies: bodies);

      await (await session()).sign(
        Uint8List.fromList([1]),
        format: SignatureFormat.cades,
        transport: transport,
      );

      final cert = bodies[0].split('&cert=').last.split('&').first;
      final parts = cert.split(',');
      expect(parts, hasLength(3), reason: 'leaf, intermediate and root');
      expect(
        TriphaseCodec.decode(parts[0]),
        SigningPlatform.certificateDer,
        reason: 'the leaf comes first',
      );
      expect(TriphaseCodec.decode(parts[2]), SigningPlatform.rootDer);
      expect(cert, contains(','));
    });

    /// A platform that cannot build a chain must still be able to sign.
    test('a platform with no chain falls back to the leaf', () async {
      platform.hasChain = false;
      final bodies = <String>[];
      final transport = signingService(bodies: bodies);

      await (await session()).sign(
        Uint8List.fromList([1]),
        format: SignatureFormat.pades,
        transport: transport,
      );

      final cert = bodies[0].split('&cert=').last.split('&').first;
      expect(cert.split(','), hasLength(1));
      expect(TriphaseCodec.decode(cert), SigningPlatform.certificateDer);
    });
  });
}
