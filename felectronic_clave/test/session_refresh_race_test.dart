import 'dart:async';

import 'package:felectronic_clave/felectronic_clave.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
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

  group('refreshToken', () {
    test('one that ends after a logout does not bring it back', () async {
      final answer = Completer<TokenResponse>();
      appAuth.onToken = () => answer.future;
      final repo = repository();
      final refreshing = repo.refreshToken();
      await pumpEventQueue();
      await repo.logout();
      answer.complete(tokens(access: 'a2', refresh: 'r2'));
      expect(await refreshing, isNull);
      expect(stored, isEmpty);
    });

    test('allows an insecure test gateway if the login does', () async {
      appAuth.onToken = () async => tokens(access: 'a2');
      await repository(
        const ClaveConfig(
          discoveryUrl: 'http://dev/.well-known/openid-configuration',
          clientId: 'c',
          redirectUri: 'r',
          userInfoUrl: 'u',
          logoutUrl: 'l',
          allowInsecureConnections: true,
        ),
      ).refreshToken();
      expect(appAuth.requests.single.allowInsecureConnections, isTrue);
      expect(stored['refresh_token'], 'r1');
    });
  });
}
