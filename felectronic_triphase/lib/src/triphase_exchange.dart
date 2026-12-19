import 'dart:typed_data';

import 'package:felectronic_triphase/src/triphase_codec.dart';
import 'package:felectronic_triphase/src/triphase_exception.dart';
import 'package:felectronic_triphase/src/triphase_request.dart';
import 'package:felectronic_triphase/src/triphase_requests.dart';
import 'package:felectronic_triphase/src/triphase_response.dart';
import 'package:felectronic_triphase/src/triphase_session.dart';
import 'package:felectronic_triphase/src/triphase_transport.dart';

/// The two requests of one signature, which share most of their [fields].
final class TriphaseExchange {
  /// Sends [fields] to [url] through [transport].
  const factory TriphaseExchange({
    required TriphaseTransport transport,
    required Uri url,
    required String fields,
  }) = TriphaseExchange._;

  const TriphaseExchange._({
    required this.transport,
    required this.url,
    required this.fields,
  });

  /// Performs each request.
  final TriphaseTransport transport;

  /// Where the service is.
  final Uri url;

  /// What [TriphaseRequests.common] built.
  final String fields;

  /// Phase one: ask the service what to sign.
  Future<TriphaseSession> preSign() async {
    final answer = await _send(TriphaseRequests.preSign(fields), 'pre-sign');
    return TriphaseSession.parse(TriphaseCodec.decodeText(answer));
  }

  /// Phase three: return the signed [session] and collect the result.
  Future<Uint8List> postSign(TriphaseSession session) async {
    if (!session.hasSignature) {
      throw const TriphaseProtocolException(
        'the session has no signature attached; sign the payload first',
      );
    }
    final body = TriphaseRequests.postSign(
      fields,
      session: session.toXmlString(),
    );
    final answer = await _send(body, 'post-sign');
    return TriphaseRequests.decodePostSignResult(answer);
  }

  Future<String> _send(String body, String phase) async =>
      _successOf(await _perform(body, phase), phase);

  Future<TriphaseResponse> _perform(String body, String phase) async {
    try {
      return await transport(TriphaseRequest(url: url, body: body));
    } on TriphaseException {
      rethrow;
    } on Object catch (error) {
      throw TriphaseTransportException(
        '$phase could not reach the service: $error',
      );
    }
  }

  /// The body of [response], if it is not a failure.
  ///
  /// The service also reports its own as `ERR-`, with a success status.
  String _successOf(TriphaseResponse response, String phase) {
    final body = response.body.trim();
    final refusal = switch (response) {
      _ when !response.isSuccess => 'HTTP ${response.statusCode}',
      _ when body.startsWith('ERR-') => body,
      _ => null,
    };
    if (refusal != null) {
      throw TriphaseServiceException(
        '$phase was rejected with $refusal',
        statusCode: response.statusCode,
        body: response.body,
      );
    }
    if (body.isEmpty) {
      throw TriphaseProtocolException('$phase returned an empty body');
    }
    return body;
  }
}
