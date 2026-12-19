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

    /// Without a format nothing is transmitted: the offline guarantee the
    /// existing API already made, which must not regress.
    test('no format signs locally and contacts nothing', () async {
      var transportCalls = 0;
      Future<TriphaseResponse> transport(TriphaseRequest request) async {
        transportCalls++;
        return const TriphaseResponse(statusCode: 200, body: 'x');
      }

      final result = await (await session()).sign(
        Uint8List.fromList([1, 2, 3]),
        transport: transport,
      );

      expect(result, SigningPlatform.signature);
      expect(transportCalls, 0, reason: 'raw signing must stay offline');
      expect(platform.signedPayloads, hasLength(1));
    });

    test('a format runs the three-phase exchange', () async {
      final bodies = <String>[];
      final transport = signingService(
        bodies: bodies,
        payload: 'payload',
        envelope: 'envelope',
      );

      final result = await (await session()).sign(
        Uint8List.fromList([1, 2, 3]),
        format: SignatureFormat.pades,
        transport: transport,
      );

      expect(utf8.decode(result), 'envelope');
      expect(bodies, hasLength(2));
      expect(bodies[0], contains('format=pades'));
      expect(bodies[0], contains('algo=SHA256withRSA'));
    });

    /// The platform signs the payload the service asked for, not the document.
    test('the key signs the service payload, not the document', () async {
      final transport = signingService(payload: 'what the service wants');

      await (await session()).sign(
        Uint8List.fromList([9, 9, 9]),
        format: SignatureFormat.xades,
        transport: transport,
      );

      expect(platform.signedPayloads, hasLength(1));
      expect(
        utf8.decode(platform.signedPayloads.single),
        'what the service wants',
        reason: 'signing the document instead would produce a bad envelope',
      );
    });
  });
}
