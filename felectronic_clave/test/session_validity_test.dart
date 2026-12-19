import 'package:felectronic_clave/felectronic_clave.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'helpers/clave_fixtures.dart';
import 'helpers/memory_storage.dart';
import 'helpers/scripted_app_auth.dart';

void main() {
  late ScriptedAppAuth appAuth;
  late Map<String, String> stored;
  late List<http.Request> sent;
  late int Function(http.Request) status;

  ClaveRepository repository([ClaveConfig config = testConfig]) =>
      ClaveRepository(
        config,
        appAuth: appAuth,
        storage: MemoryStorage(stored),
        httpClient: ClaveHttpClient(
          MockClient((request) async {
            sent.add(request);
            return http.Response('{"sub":"1"}', status(request));
          }),
        ),
      );

  setUp(() {
    appAuth = ScriptedAppAuth();
    stored = {'access_token': 'a1', 'refresh_token': 'r1', 'document': 'dni'};
    sent = [];
    status = (_) => 200;
  });

  group('getValidToken', () {
    test('does not ask the server while the token is fresh', () async {
      final token = stored['access_token'] = jwt(const Duration(minutes: 5));
      expect(await repository().getValidToken(), token);
      expect(appAuth.requests, isEmpty);
    });

    test('refreshes one that is about to expire', () async {
      stored['access_token'] = jwt(const Duration(seconds: 5));
      appAuth.onToken = () async => tokens(access: 'a2');
      expect(await repository().getValidToken(), 'a2');
    });
  });

  group('validateToken', () {
    test('takes one request while the token is fresh', () async {
      stored['access_token'] = jwt(const Duration(minutes: 5));
      expect(await repository().validateToken(), {'sub': '1'});
      expect(appAuth.requests, isEmpty);
      expect(sent, hasLength(1));
    });

    test('renews a fresh token the server has revoked, once', () async {
      stored['access_token'] = jwt(const Duration(minutes: 5));
      appAuth.onToken = () async => tokens(access: 'a2');
      status = (r) => r.headers['Authorization'] == 'Bearer a2' ? 200 : 401;
      expect(await repository().validateToken(), {'sub': '1'});
    });

    test('ends a session the server rejects twice', () async {
      stored['access_token'] = jwt(const Duration(minutes: 5));
      appAuth.onToken = () async => tokens(access: 'a2');
      status = (_) => 401;
      expect(await repository().validateToken(), isEmpty);
      expect(stored, isEmpty);
    });
  });

  test('logout forgets everything before it tells the server', () async {
    status = (_) {
      expect(stored, isEmpty);
      return 200;
    };
    await repository().logout();
    expect(sent.single.bodyFields['refresh_token'], 'r1');
  });
}
