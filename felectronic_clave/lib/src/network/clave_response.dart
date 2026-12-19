import 'dart:convert';

import 'package:felectronic_clave/src/network/clave_api_exception.dart';
import 'package:http/http.dart' as http;

/// Whether [response] is a success: any 2xx, since a creation answers 201.
bool isClaveSuccess(http.Response response) =>
    response.statusCode >= 200 && response.statusCode < 300;

/// The JSON object in [response], or a [ClaveApiException] if it failed.
Map<String, dynamic> decodeClaveResponse(http.Response response) {
  if (!isClaveSuccess(response)) {
    throw ClaveApiException(response.statusCode, _failureDetail(response.body));
  }
  if (response.body.isEmpty) return {};
  try {
    final decoded = jsonDecode(response.body);
    return decoded is Map<String, dynamic> ? decoded : {};
  } on FormatException catch (e) {
    throw ClaveApiException(
      response.statusCode,
      'expected JSON but could not parse it: ${e.message}',
    );
  }
}

/// The server's own message in a failure [body], or all of it.
///
/// The two Cl@ve Movil endpoints are different services. The notification API
/// answers `{"messages":[{"details":"..."}]}`, and Keycloak, which validates,
/// `{"error":"...","error_description":"..."}`.
String _failureDetail(String body) => switch (_tryDecode(body)) {
  {'messages': [{'details': final String details}, ...]} => details,
  {'error_description': final String description} => description,
  _ => body,
};

Object? _tryDecode(String body) {
  try {
    return jsonDecode(body);
  } on FormatException {
    return null;
  }
}
