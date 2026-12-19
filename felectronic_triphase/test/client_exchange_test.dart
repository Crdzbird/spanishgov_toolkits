import 'dart:convert';
import 'dart:typed_data';

import 'package:felectronic_triphase/felectronic_triphase.dart';
import 'package:test/test.dart';

import 'helpers/fake_service.dart';

void main() {
  final document = Uint8List.fromList(utf8.encode('the document to sign'));
  const certificate = 'Q2VydA';

  group('client', () {
    test('runs all three phases and returns the assembled signature', () async {
      final payload = utf8.encode('what the service wants signed');
      final expected = utf8.encode('the finished envelope');
      final fake = fakeService(
        preResponse: sessionXml(base64.encode(payload)),
        postResponse:
            'OK NEWID=${base64Url.encode(expected).replaceAll('=', '')}',
      );

      var signedPayload = <int>[];
      final result = await TriphaseClient(transport: fake.transport).sign(
        document: document,
        certificateBase64: certificate,
        format: SignatureFormat.cades,
        algorithm: SignatureAlgorithm.sha256withRsa,
        signPkcs1: (bytes) async {
          signedPayload = bytes;
          return Uint8List.fromList([0xAA, 0xBB]);
        },
      );

      expect(
        signedPayload,
        payload,
        reason: 'signs what the service asked for',
      );
      expect(result, expected);
      expect(fake.bodies, hasLength(2));
      expect(fake.bodies[0], startsWith('op=pre'));
      expect(fake.bodies[1], startsWith('op=post'));
    });

    test('the signature reaches the service in the session', () async {
      final fake = fakeService(
        preResponse: sessionXml(base64.encode(utf8.encode('x'))),
        postResponse:
            'OK NEWID='
            '${base64Url.encode(utf8.encode('done')).replaceAll('=', '')}',
      );

      await TriphaseClient(transport: fake.transport).sign(
        document: document,
        certificateBase64: certificate,
        format: SignatureFormat.pades,
        algorithm: SignatureAlgorithm.sha256withRsa,
        signPkcs1: (_) async => Uint8List.fromList([0x11, 0x22]),
      );

      final sessionParam = Uri.splitQueryString(fake.bodies[1])['session']!;
      final sessionXmlSent = utf8.decode(TriphaseCodec.decode(sessionParam));
      expect(sessionXmlSent, contains(base64.encode([0x11, 0x22])));
    });
  });
}
