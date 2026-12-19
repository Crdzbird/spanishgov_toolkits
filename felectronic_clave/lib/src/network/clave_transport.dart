import 'dart:async';

import 'package:felectronic_clave/src/network/clave_network_exception.dart';
import 'package:felectronic_clave/src/network/clave_response.dart';
import 'package:http/http.dart' as http;

/// Sends a request and reads the answer.
final class ClaveTransport {
  /// Sends through the given client, giving each request [timeout].
  const ClaveTransport(this._client, this.timeout);

  final http.Client _client;

  /// How long any single request may take before it is abandoned.
  final Duration timeout;

  /// Posts [body], as a form if it is a map, and reads the JSON answer.
  Future<Map<String, dynamic>> post(
    String url, {
    required Object body,
    Map<String, String> headers = const {},
  }) async => decodeClaveResponse(await postRaw(url, body, headers));

  /// Gets [url] and reads the JSON answer.
  Future<Map<String, dynamic>> get(
    String url,
    Map<String, String> headers,
  ) async => decodeClaveResponse(
    await _send(() => _client.get(Uri.parse(url), headers: headers)),
  );

  /// Posts [body], as a form if it is a map, and answers as is.
  Future<http.Response> postRaw(
    String url,
    Object body,
    Map<String, String> headers,
  ) => _send(() => _client.post(Uri.parse(url), headers: headers, body: body));

  /// Turns every failure to get an answer into a [ClaveNetworkException], so
  /// that a caller can tell "unreachable" from "rejected".
  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(timeout);
    } on TimeoutException {
      throw ClaveNetworkException('the request timed out after $timeout');
    } on http.ClientException catch (e) {
      throw ClaveNetworkException(e.message);
    } on Exception catch (e) {
      throw ClaveNetworkException('$e');
    }
  }

  /// Releases the underlying HTTP client.
  void close() => _client.close();
}
