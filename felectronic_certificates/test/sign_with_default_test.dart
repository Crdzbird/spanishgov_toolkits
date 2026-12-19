import 'dart:convert';
import 'dart:typed_data';

import 'package:felectronic_certificates/felectronic_certificates.dart';
import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/signing_platform.dart';
import 'helpers/signing_service.dart';

void main() {
  group('signWithDefaultCertificate', () {
    late SigningPlatform platform;

    setUp(() {
      platform = SigningPlatform();
      FelectronicCertificatesPlatform.instance = platform;
    });

    /// The top-level function must keep its offline behavior by default,
    /// exactly as the session method does.
    test('no format delegates straight to the platform', () async {
      var calls = 0;
      Future<TriphaseResponse> transport(TriphaseRequest request) async {
        calls++;
        return const TriphaseResponse(statusCode: 200, body: 'x');
      }

      final result = await signWithDefaultCertificate(
        Uint8List.fromList([1, 2, 3]),
        transport: transport,
      );

      expect(result, SigningPlatform.signature);
      expect(calls, 0);
    });

    test('a format runs the exchange', () async {
      final bodies = <String>[];
      final transport = signingService(bodies: bodies, envelope: 'top-level');

      final result = await signWithDefaultCertificate(
        Uint8List.fromList([1]),
        algorithm: CertSignAlgorithm.sha512rsa,
        format: SignatureFormat.cades,
        transport: transport,
      );

      expect(utf8.decode(result), 'top-level');
      expect(bodies[0], contains('algo=SHA512withRSA'));
      expect(bodies[0], contains('format=cades'));
    });

    /// Unlike the session method, this entry point has to find a certificate
    /// first. Saying so beats a null dereference or an opaque platform error.
    test('a format with no default certificate is a clear error', () async {
      platform.hasDefault = false;

      await expectLater(
        signWithDefaultCertificate(
          Uint8List.fromList([1]),
          format: SignatureFormat.pades,
          transport: (_) async =>
              const TriphaseResponse(statusCode: 200, body: 'x'),
        ),
        throwsA(isA<StateError>()),
      );
    });

    /// Raw signing does not need one, and must not start requiring it.
    test('no format still works without a default certificate', () async {
      platform.hasDefault = false;
      expect(
        await signWithDefaultCertificate(Uint8List.fromList([1])),
        SigningPlatform.signature,
      );
    });
  });
}
