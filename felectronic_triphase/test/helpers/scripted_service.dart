import 'dart:convert';
import 'dart:typed_data';

import 'package:felectronic_triphase/felectronic_triphase.dart';

const preParam = '<param n="PRE">AQID</param>';

Future<Uint8List> signWithAnswers(List<String> answers, {List<String>? sent}) {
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

String encodedAnswer(String text) => base64Url.encode(utf8.encode(text));

String signedSession(
  String xml, [
  List<List<int>> signatures = const [
    [7],
  ],
]) {
  final session = TriphaseSession.parse(xml)
    ..attachSignatures([for (final s in signatures) Uint8List.fromList(s)]);
  return session.toXmlString();
}
