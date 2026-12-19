import 'dart:convert';
import 'dart:typed_data';

import 'package:felectronic_triphase/felectronic_triphase.dart';
import 'package:test/test.dart';

const _pre = '<param n="PRE">AQID</param>';

Future<Uint8List> _sign(List<String> answers, {List<String>? sent}) {
  var call = 0;
  return TriphaseClient(
    transport: (request) async {
      sent?.add(request.body);
      return TriphaseResponse(statusCode: 200, body: answers[call++]);
    },
  ).sign(
    document: Uint8List.fromList([1, 2, 3]),
    certificateBase64: 'Q2VydA==',
    format: SignatureFormat.cades,
    algorithm: SignatureAlgorithm.sha256withRsa,
    signPkcs1: (payload) async => Uint8List.fromList([...payload, 9]),
  );
}

String _encoded(String text) => base64Url.encode(utf8.encode(text));

String _signed(
  String xml, [
  List<List<int>> signatures = const [
    [7],
  ],
]) {
  final session = TriphaseSession.parse(xml)
    ..attachSignatures([for (final s in signatures) Uint8List.fromList(s)]);
  return session.toXmlString();
}

void main() {
  test('an OK with no signature is a failure, not an empty signature', () {
    for (final answer in ['OK', 'OK NEWID=', 'OK NEWID=\n']) {
      expect(
        _sign([_encoded('<xml>$_pre</xml>'), answer]),
        throwsA(isA<TriphaseServiceException>()),
      );
    }
  });

  test('an answer that is not text is a protocol failure', () {
    expect(
      _sign([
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
        _signed(xml),
        '<xml>$pre\n<param n="PK1">Bw==</param>\n'
        '<param n="Z">&amp;</param></xml>',
      );
    }
  });

  test('every payload is signed, each beside its own', () async {
    const second = '<param n="PRE">BAUG</param>';
    const xml = '<xml><a>$_pre</a><a>$second</a></xml>';
    final sent = <String>[];
    await _sign([_encoded(xml), 'OK NEWID=AQ=='], sent: sent);
    final session = TriphaseCodec.decodeText(sent[1].split('&session=').last);
    expect(session, contains('$_pre\n<param n="PK1">AQIDCQ==</param>\n</a>'));
    expect(session, contains('$second\n<param n="PK1">BAUGCQ==</param>\n</a>'));
  });

  test('a session needs as many signatures as payloads', () {
    expect(
      () => _signed('<xml>$_pre</xml>', [
        [1],
        [2],
      ]),
      throwsA(isA<TriphaseProtocolException>()),
    );
  });

  test('both requests carry the same document', () async {
    final sent = <String>[];
    await _sign([_encoded('<xml>$_pre</xml>'), 'OK NEWID=AQ=='], sent: sent);
    final [pre, post] = sent;
    expect(post.split('&session=').first, pre.replaceFirst('pre', 'post'));
  });
}
