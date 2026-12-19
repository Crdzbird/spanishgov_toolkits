import 'dart:convert';

import 'package:felectronic_triphase/felectronic_triphase.dart';

/// A session document shaped like the service's.
String sessionXml(String preBase64) => <String>[
  '<xml>',
  '<firmas>',
  '<firma>',
  '<param n="NEED_PRE">true</param>',
  '<param n="PRE">$preBase64</param>',
  '</firma>',
  '</firmas>',
  '</xml>',
].join();

/// Encodes an answer as the service does, in base64url without padding.
String encodeResponse(String text) =>
    base64Url.encode(utf8.encode(text)).replaceAll('=', '');

/// A service that answers pre-sign then post-sign, recording both bodies.
({TriphaseTransport transport, List<String> bodies}) fakeService({
  required String preResponse,
  String postResponse = 'OK NEWID=',
  int status = 200,
}) {
  final bodies = <String>[];
  Future<TriphaseResponse> transport(TriphaseRequest request) async {
    bodies.add(request.body);
    return TriphaseResponse(
      statusCode: status,
      body: bodies.length == 1 ? encodeResponse(preResponse) : postResponse,
    );
  }

  return (transport: transport, bodies: bodies);
}
