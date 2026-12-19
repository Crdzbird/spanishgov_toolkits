import 'dart:convert';
import 'dart:typed_data';

import 'package:felectronic_triphase/felectronic_triphase.dart';
import 'package:test/test.dart';

import 'helpers/fake_service.dart';

void main() {
  final document = Uint8List.fromList(utf8.encode('the document to sign'));
  const certificate = 'Q2VydA';

  TriphaseExchange exchange(TriphaseTransport transport) => TriphaseExchange(
    transport: transport,
    url: TriphaseClient.defaultServiceUrl,
    fields: 'cop=sign',
  );

  group('client', () {
    test('the private key is used exactly once', () async {
      final fake = fakeService(
        preResponse: sessionXml(base64.encode(utf8.encode('x'))),
        postResponse:
            'OK NEWID='
            '${base64Url.encode(utf8.encode('d')).replaceAll('=', '')}',
      );
      var calls = 0;
      await TriphaseClient(transport: fake.transport).sign(
        document: document,
        certificateBase64: certificate,
        format: SignatureFormat.cades,
        algorithm: SignatureAlgorithm.sha256withRsa,
        signPkcs1: (_) async {
          calls++;
          return Uint8List.fromList([1]);
        },
      );
      expect(calls, 1);
    });

    test('post-sign refuses a session that was never signed', () async {
      final fake = fakeService(preResponse: sessionXml(base64.encode([1])));
      final client = exchange(fake.transport);
      final session = await client.preSign();

      await expectLater(
        client.postSign(session),
        throwsA(isA<TriphaseProtocolException>()),
      );
    });
  });
}
