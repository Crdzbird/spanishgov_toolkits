import 'dart:convert';

import 'package:felectronic_clave/src/network/clave_key_values.dart';
import 'package:felectronic_clave/src/network/clave_response.dart';
import 'package:felectronic_clave/src/network/clave_transport.dart';
import 'package:http/http.dart' as http;

export 'package:felectronic_clave/src/network/clave_api_exception.dart';
export 'package:felectronic_clave/src/network/clave_key_values.dart';
export 'package:felectronic_clave/src/network/clave_network_exception.dart';

/// {@template clave_http_client}
/// HTTP client for the Cl@ve REST endpoints.
///
/// Login itself goes through `flutter_appauth`.
///
/// Throws `ClaveApiException` when the server answers with a failure, and
/// `ClaveNetworkException` when it does not answer within [timeout].
/// {@endtemplate}
class ClaveHttpClient {
  /// Creates a client over [client], giving each request [timeout].
  ClaveHttpClient([
    http.Client? client,
    this.timeout = const Duration(seconds: 30),
  ]) : _transport = ClaveTransport(client ?? http.Client(), timeout);

  final ClaveTransport _transport;

  /// How long any single request may take.
  final Duration timeout;

  static const _form = {'Content-Type': 'application/x-www-form-urlencoded'};

  /// Creates a Cl@ve Movil notification code.
  ///
  /// The credentials go in the headers here, and in the body of
  /// [validateNotificationCode], which is another service.
  Future<Map<String, dynamic>> createNotificationCode({
    required String url,
    required String clientId,
    required String document,
    required String contrast,
    String? clientSecret,
  }) => _transport.post(
    url,
    headers: {
      'Content-Type': 'application/json',
      'client_id': clientId,
      'client_secret': ?clientSecret,
    },
    body: jsonEncode(
      ClaveKeyValues.envelope({
        ClaveKeyValues.document: document,
        ClaveKeyValues.contrast: contrast,
      }),
    ),
  );

  /// Validates a Cl@ve Movil notification code (polls for user approval).
  Future<Map<String, dynamic>> validateNotificationCode({
    required String url,
    required String clientId,
    required String nif,
    required String tokenClaveMovil,
    String? clientSecret,
  }) => _transport.post(
    url,
    headers: _form,
    body: {
      'grant_type': 'password',
      'nif': nif,
      'token_clave_movil': tokenClaveMovil,
      'idp': 'AEAT',
      'client_id': clientId,
      'client_secret': ?clientSecret,
    },
  );

  /// Reads the userInfo endpoint for the given [accessToken].
  Future<Map<String, dynamic>> getUserInfo({
    required String url,
    required String accessToken,
  }) => _transport.get(url, {'Authorization': 'Bearer $accessToken'});

  /// Posts a logout request. Returns whether the server accepted it.
  Future<bool> logout({
    required String url,
    required String clientId,
    required String accessToken,
    required String refreshToken,
    String? clientSecret,
  }) async => isClaveSuccess(
    await _transport.postRaw(
      url,
      {
        'client_id': clientId,
        'client_secret': ?clientSecret,
        'refresh_token': refreshToken,
      },
      {..._form, 'Authorization': 'Bearer $accessToken'},
    ),
  );

  /// Releases the HTTP client.
  void close() => _transport.close();
}
