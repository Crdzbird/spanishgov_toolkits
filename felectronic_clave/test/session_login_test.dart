import 'package:felectronic_clave/felectronic_clave.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'helpers/clave_fixtures.dart';
import 'helpers/memory_storage.dart';
import 'helpers/missing_app_auth.dart';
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

  group('login', () {
    AuthorizationTokenResponse granted(String? refresh) =>
        AuthorizationTokenResponse(
          'new',
          refresh,
          DateTime.now().add(const Duration(hours: 1)),
          null,
          null,
          null,
          null,
          null,
        );

    test('does not keep the refresh token of the last session', () async {
      appAuth.onLogin = granted(null);
      final result = await repository().login(method: ClaveAuthMethod.clavePin);
      expect(stored['access_token'], 'new');
      expect(stored['refresh_token'], isNull);
      expect(result.expiresAt, result.expiresAt);
      expect(result.isTokenExpired, isFalse);
    });

    test('a platform without AppAuth gives a ClaveError', () {
      expect(
        ClaveRepository(
          testConfig,
          appAuth: MissingAppAuth(),
          storage: MemoryStorage(stored),
        ).login(method: ClaveAuthMethod.clavePin),
        throwsA(isA<ClaveUnknownError>()),
      );
    });

    test('known endpoints save the discovery document', () async {
      appAuth.onLogin = granted('r');
      await repository().login(method: ClaveAuthMethod.clavePin);
      await repository(
        const ClaveConfig(
          discoveryUrl: 'd',
          clientId: 'c',
          redirectUri: 'r',
          userInfoUrl: 'u',
          logoutUrl: 'l',
          authorizationUrl: 'https://idp.example/auth',
          tokenUrl: 'https://idp.example/token',
        ),
      ).login(method: ClaveAuthMethod.clavePin);
      final [discovered, known] = appAuth.requests;
      expect(discovered.discoveryUrl, isNotNull);
      expect(known.discoveryUrl, isNull);
      expect(
        known.serviceConfiguration?.tokenEndpoint,
        'https://idp.example/token',
      );
    });
  });
}
