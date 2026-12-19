import 'package:felectronic_clave/felectronic_clave.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('logout', () {
    /// The body names the session to end; an earlier revision sent the access
    /// token as a `token` field with no header, which is a different request.
    test('the access token authenticates the call as a bearer', () async {
      late http.Request seen;
      final client = ClaveHttpClient(
        MockClient((req) async {
          seen = req;
          return http.Response('', 204);
        }),
      );

      await client.logout(
        url: 'https://x/logout',
        clientId: 'c',
        clientSecret: 's',
        accessToken: 'at',
        refreshToken: 'rt',
      );

      expect(seen.headers['Authorization'], 'Bearer at');
      expect(seen.body, contains('refresh_token=rt'));
      expect(seen.body, isNot(contains('token=at')));
    });
  });
}
