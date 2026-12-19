import 'dart:convert';

import 'package:felectronic_certificates/felectronic_certificates.dart';

/// A signing service that asks for a signature of [payload], then answers with
/// [envelope], keeping what it was sent in [bodies].
TriphaseTransport signingService({
  List<String>? bodies,
  String payload = 'p',
  String envelope = 'e',
}) {
  final sent = bodies ?? [];
  final encoded = base64.encode(utf8.encode(payload));
  return (request) async {
    sent.add(request.body);
    return TriphaseResponse(
      statusCode: 200,
      body: sent.length == 1
          ? _encode('<xml><firma><param n="PRE">$encoded</param></firma></xml>')
          : 'OK NEWID=${_encode(envelope)}',
    );
  };
}

String _encode(String text) =>
    base64Url.encode(utf8.encode(text)).replaceAll('=', '');
