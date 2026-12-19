import 'dart:convert';

import 'package:felectronic_triphase/felectronic_triphase.dart';
import 'package:test/test.dart';

import 'helpers/scripted_service.dart';

void main() {
  test('an OK with no signature is a failure, not an empty signature', () {
    for (final answer in ['OK', 'OK NEWID=', 'OK NEWID=\n']) {
      expect(
        signWithAnswers([encodedAnswer('<xml>$preParam</xml>'), answer]),
        throwsA(isA<TriphaseServiceException>()),
      );
    }
  });

  test('an answer that is not text is a protocol failure', () {
    expect(
      signWithAnswers([
        base64.encode([0xFF, 0xFE, 0x80]),
      ]),
      throwsA(isA<TriphaseProtocolException>()),
    );
  });

  test('line breaks in base64 are ignored', () {
    expect(TriphaseCodec.decode('AQID\r\n BAUG\n'), [1, 2, 3, 4, 5, 6]);
  });

  test('the signature goes after PRE however its tag is written', () {
    for (final pre in [
      "<param n='PRE'>AQID</param>",
      '<param  n="PRE" >AQID</param >',
      '<param n="PRE"><![CDATA[AQID]]></param>',
    ]) {
      final xml = '<xml>$pre<param n="Z">&amp;</param></xml>';
      expect(TriphaseSession.parse(xml).payloadToSign, [1, 2, 3]);
      expect(
        signedSession(xml),
        '<xml>$pre\n<param n="PK1">Bw==</param>\n'
        '<param n="Z">&amp;</param></xml>',
      );
    }
  });

  test('every payload is signed, each beside its own', () async {
    const second = '<param n="PRE">BAUG</param>';
    const xml = '<xml><a>$preParam</a><a>$second</a></xml>';
    final sent = <String>[];
    await signWithAnswers([encodedAnswer(xml), 'OK NEWID=AQ=='], sent: sent);
    final session = TriphaseCodec.decodeText(sent[1].split('&session=').last);
    expect(
      session,
      contains('$preParam\n<param n="PK1">AQIDCQ==</param>\n</a>'),
    );
    expect(session, contains('$second\n<param n="PK1">BAUGCQ==</param>\n</a>'));
  });

  test('a session needs as many signatures as payloads', () {
    expect(
      () => signedSession('<xml>$preParam</xml>', [
        [1],
        [2],
      ]),
      throwsA(isA<TriphaseProtocolException>()),
    );
  });

  test('both requests carry the same document', () async {
    final sent = <String>[];
    await signWithAnswers([
      encodedAnswer('<xml>$preParam</xml>'),
      'OK NEWID=AQ==',
    ], sent: sent);
    final [pre, post] = sent;
    expect(post.split('&session=').first, pre.replaceFirst('pre', 'post'));
  });
}
