import 'dart:convert';
import 'dart:typed_data';

import 'package:felectronic_triphase/felectronic_triphase.dart';
import 'package:test/test.dart';

void main() {
  final document = Uint8List.fromList(utf8.encode('the document to sign'));
  const certificate = 'Q2VydA';

  group('request bodies', () {
    test('post-sign differs from pre-sign by op and the session', () {
      final body = TriphaseRequests.postSign(
        TriphaseRequests.common(
          certificateBase64: certificate,
          document: document,
          format: SignatureFormat.xades,
          algorithm: SignatureAlgorithm.sha512withRsa,
          extraParams: '',
        ),
        session: '<xml/>',
      );
      expect(body, startsWith('op=post&cop=sign'));
      expect(body, contains('format=xades'));
      expect(body, contains('algo=SHA512withRSA'));
      expect(body, contains('&session='));
    });

    /// The post-sign body is plain text carrying a base64 payload after the
    /// prefix: it is not itself base64. An earlier revision decoded the whole
    /// body first, and the fake encoded its responses to match, so both were
    /// wrong together and the tests passed.
    test('the post-sign body is plain text, not base64', () {
      final payload = utf8.encode('the finished envelope');
      final body = 'OK NEWID=${base64Url.encode(payload)}';
      expect(TriphaseRequests.decodePostSignResult(body), payload);
    });

    test('a post-sign body is trimmed before it is read', () {
      final body = '  OK NEWID=${base64Url.encode(utf8.encode('x'))}\n';
      expect(TriphaseRequests.decodePostSignResult(body), utf8.encode('x'));
    });

    /// Android requires the OK prefix and reports the body otherwise.
    /// Stripping unconditionally would turn a rejection into a base64 error
    /// several steps later, pointing at the wrong thing.
    test('a body without the OK prefix is a failure', () {
      expect(
        () => TriphaseRequests.decodePostSignResult('KO something went wrong'),
        throwsA(isA<TriphaseServiceException>()),
      );
      expect(
        () => TriphaseRequests.decodePostSignResult('ERR-06: bad document'),
        throwsA(isA<TriphaseServiceException>()),
      );
    });
  });
}
