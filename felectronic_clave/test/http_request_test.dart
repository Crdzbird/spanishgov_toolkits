import 'dart:async';

import 'package:felectronic_clave/felectronic_clave.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('transport failures', () {
    test('a stalled request is abandoned at the timeout', () async {
      final client = ClaveHttpClient(
        MockClient((_) => Completer<http.Response>().future),
        const Duration(milliseconds: 50),
      );
      await expectLater(
        client.getUserInfo(url: 'https://x/ui', accessToken: 'at'),
        throwsA(isA<ClaveNetworkException>()),
      );
    });

    test('a transport error is not mistaken for a rejection', () async {
      final client = ClaveHttpClient(
        MockClient((_) async => throw http.ClientException('no route')),
      );
      await expectLater(
        client.getUserInfo(url: 'https://x/ui', accessToken: 'at'),
        throwsA(isA<ClaveNetworkException>()),
      );
    });
  });

  group('request shape', () {
    test('a public client sends no client_secret', () async {
      late http.Request seen;
      final client = ClaveHttpClient(
        MockClient((req) async {
          seen = req;
          return http.Response('{}', 200);
        }),
      );
      await client.validateNotificationCode(
        url: 'https://x/validate',
        clientId: 'c',
        nif: '12345678Z',
        tokenClaveMovil: 'tok',
      );
      expect(seen.body, isNot(contains('client_secret')));
      expect(seen.body, contains('grant_type=password'));
    });

    test('a confidential client sends the secret it was given', () async {
      late http.Request seen;
      final client = ClaveHttpClient(
        MockClient((req) async {
          seen = req;
          return http.Response('{}', 200);
        }),
      );
      await client.validateNotificationCode(
        url: 'https://x/validate',
        clientId: 'c',
        clientSecret: 's3cret',
        nif: '12345678Z',
        tokenClaveMovil: 'tok',
      );
      expect(seen.body, contains('client_secret=s3cret'));
    });

    test('logout reports whether the server accepted it', () async {
      final ok = ClaveHttpClient(
        MockClient((_) async => http.Response('', 204)),
      );
      expect(
        await ok.logout(
          url: 'https://x/logout',
          clientId: 'c',
          accessToken: 'at',
          refreshToken: 'rt',
        ),
        isTrue,
      );
    });
  });
}
