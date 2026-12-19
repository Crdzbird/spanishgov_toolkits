import 'package:felectronic_clave/felectronic_clave.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('status handling', () {
    test('any 2xx is a success, not only 200', () async {
      final client = ClaveHttpClient(
        MockClient(
          (_) async => http.Response('{"token_clave_movil":"t"}', 201),
        ),
      );
      final body = await client.createNotificationCode(
        url: 'https://x/create',
        clientId: 'c',
        document: '12345678Z',
        contrast: '01-01-2030',
      );
      expect(body['token_clave_movil'], 't');
    });

    test('a non-2xx carries the status through', () async {
      final client = ClaveHttpClient(
        MockClient((_) async => http.Response('nope', 409)),
      );
      await expectLater(
        client.createNotificationCode(
          url: 'https://x/create',
          clientId: 'c',
          document: '12345678Z',
          contrast: '01-01-2030',
        ),
        throwsA(
          isA<ClaveApiException>().having((e) => e.statusCode, 'status', 409),
        ),
      );
    });

    test('the detail message is lifted out of a Cl@ve error body', () async {
      final client = ClaveHttpClient(
        MockClient(
          (_) async => http.Response(
            '{"messages":[{"details":"Contraste no valido"}]}',
            400,
          ),
        ),
      );
      await expectLater(
        client.createNotificationCode(
          url: 'https://x/create',
          clientId: 'c',
          document: '12345678Z',
          contrast: 'bad',
        ),
        throwsA(
          isA<ClaveApiException>().having(
            (e) => e.body,
            'body',
            'Contraste no valido',
          ),
        ),
      );
    });

    /// Both used to come back as an empty map, and the caller logged the user
    /// out for either.
    test('userInfo distinguishes a rejected token from an outage', () async {
      for (final status in [401, 503]) {
        final client = ClaveHttpClient(
          MockClient((_) async => http.Response('', status)),
        );
        await expectLater(
          client.getUserInfo(url: 'https://x/ui', accessToken: 'at'),
          throwsA(
            isA<ClaveApiException>().having(
              (e) => e.statusCode,
              'status',
              status,
            ),
          ),
        );
      }
    });
  });
}
