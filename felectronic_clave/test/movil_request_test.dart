import 'dart:convert';

import 'package:felectronic_clave/felectronic_clave.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Every expectation here is taken from the reference client that runs against
/// the real Cl@ve service, not from reading the specification.
void main() {
  group('Cl@ve Movil notification API', () {
    /// The regression this guards: sending {"doc":...,"contraste":...} is a
    /// body this endpoint does not accept, so Cl@ve Movil never worked.
    test('the create body is a params envelope, not a flat object', () async {
      late http.Request seen;
      final client = ClaveHttpClient(
        MockClient((req) async {
          seen = req;
          return http.Response('{}', 200);
        }),
      );

      await client.createNotificationCode(
        url: 'https://x/claveMovil',
        clientId: 'c',
        document: '12345678Z',
        contrast: '01-01-2030',
      );

      expect(jsonDecode(seen.body), {
        'params': [
          {'key': 'doc', 'value': '12345678Z'},
          {'key': 'contraste', 'value': '01-01-2030'},
        ],
      });
    });

    /// The two Movil endpoints genuinely disagree: headers here, body on
    /// validate. Neither is a mistake to be tidied.
    test('credentials go in the headers on create', () async {
      late http.Request seen;
      final client = ClaveHttpClient(
        MockClient((req) async {
          seen = req;
          return http.Response('{}', 200);
        }),
      );

      await client.createNotificationCode(
        url: 'https://x/claveMovil',
        clientId: 'c',
        clientSecret: 's3cret',
        document: '12345678Z',
        contrast: '01-01-2030',
      );

      expect(seen.headers['client_id'], 'c');
      expect(seen.headers['client_secret'], 's3cret');
      expect(seen.body, isNot(contains('client_secret')));
    });
  });
}
