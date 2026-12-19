import 'package:felectronic_clave/felectronic_clave.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'helpers/app_auth_answers.dart';
import 'helpers/fake_app_auth.dart';
import 'helpers/fake_gateway.dart';
import 'helpers/fake_token_storage.dart';

void main() {
  late FakeAppAuth appAuth;
  late FakeTokenStorage storage;
  late ClaveRepository repo;

  setUp(() {
    appAuth = FakeAppAuth();
    storage = FakeTokenStorage();
    repo = ClaveRepository(
      fakeGateway,
      appAuth: appAuth,
      storage: storage,
      httpClient: ClaveHttpClient(
        MockClient((_) async => http.Response('{}', 200)),
      ),
    );
  });

  group('login failure mapping', () {
    /// No OAuth error, no network hint: the fallback branch. It must still
    /// not claim the user cancelled.
    test('a bare platform failure is unknown, not cancelled', () async {
      appAuth.authorizeThrows = PlatformException(
        code: 'authorize_and_exchange_code_failed',
        message: 'something else went wrong',
      );
      await expectLater(
        repo.login(method: ClaveAuthMethod.clavePin),
        throwsA(
          isA<ClaveUnknownError>().having(
            (e) => e.message,
            'message',
            'something else went wrong',
          ),
        ),
      );
    });

    test('a success with no access token is not a cancellation', () async {
      appAuth.authorizeReturns = loginTokens();
      await expectLater(
        repo.login(method: ClaveAuthMethod.clavePin),
        throwsA(isA<ClaveUnknownError>()),
      );
    });

    test('a successful login stores both tokens', () async {
      appAuth.authorizeReturns = loginTokens(access: 'at', refresh: 'rt');
      final result = await repo.login(method: ClaveAuthMethod.clavePin);
      expect(result.accessToken, 'at');
      expect(storage.values['access'], 'at');
      expect(storage.values['refresh'], 'rt');
    });
  });
}
