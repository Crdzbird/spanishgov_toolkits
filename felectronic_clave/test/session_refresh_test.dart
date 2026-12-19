import 'dart:async';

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
  });
}
