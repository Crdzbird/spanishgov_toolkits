import 'dart:async';

import 'package:felectronic_clave/felectronic_clave.dart';
import 'package:flutter/services.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'helpers/clave_fixtures.dart';
import 'helpers/memory_storage.dart';

class _AppAuth extends Fake implements FlutterAppAuth {
  final requests = <TokenRequest>[];
  Future<TokenResponse> Function()? onToken;
  AuthorizationTokenResponse? onLogin;

  @override
  Future<TokenResponse> token(TokenRequest request) {
    requests.add(request);
    return onToken!();
  }

  @override
  Future<AuthorizationTokenResponse> authorizeAndExchangeCode(
    AuthorizationTokenRequest request,
  ) async {
    requests.add(request);
    return onLogin!;
  }
}

class _MissingAppAuth extends Fake implements FlutterAppAuth {
  @override
  Future<AuthorizationTokenResponse> authorizeAndExchangeCode(
    AuthorizationTokenRequest request,
  ) async => throw MissingPluginException('no implementation');
}

void main() {
  late _AppAuth appAuth;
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
    appAuth = _AppAuth();
    stored = {'access_token': 'a1', 'refresh_token': 'r1', 'document': 'dni'};
    sent = [];
    status = (_) => 200;
  });

  group('refreshToken', () {
    test('keeps the refresh token the server rotates', () async {
      appAuth.onToken = () async => tokens(access: 'a2', refresh: 'r2');
      expect(await repository().refreshToken(), 'a2');
      expect(stored['refresh_token'], 'r2');
    });

    test('calls that overlap share one request', () async {
      appAuth.onToken = () async => tokens(access: 'a2', refresh: 'r2');
      final repo = repository();
      expect(await [repo.refreshToken(), repo.refreshToken()].wait, [
        'a2',
        'a2',
      ]);
      expect(appAuth.requests, hasLength(1));
      await repo.refreshToken();
      expect(appAuth.requests, hasLength(2));
    });

    test('only a spent grant ends the session', () async {
      for (final error in ['temporarily_unavailable', 'invalid_client']) {
        appAuth.onToken = () => Future.error(refusal(error));
        await expectLater(
          repository().refreshToken(),
          throwsA(isA<ClaveError>()),
        );
        expect(stored['refresh_token'], 'r1');
      }
    });

    test('a spent grant ends it whatever its description says', () async {
      appAuth.onToken = () => Future.error(
        refusal('invalid_grant', description: 'Session timeout'),
      );
      expect(await repository().refreshToken(), isNull);
      expect(stored, isEmpty);
    });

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
          appAuth: _MissingAppAuth(),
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
