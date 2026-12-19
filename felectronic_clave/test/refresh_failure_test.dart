import 'package:felectronic_clave/felectronic_clave.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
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

  group('refreshToken', () {
    /// The refresh token was never rejected: losing it here would log a user
    /// out for a tunnel or a flaky connection.
    test('an unreachable IDP does not throw the session away', () async {
      storage.values['refresh'] = 'rt';
      storage.values['access'] = 'at';
      appAuth.tokenThrows = FlutterAppAuthPlatformException(
        code: 'token_failed',
        message: 'Network error',
        platformErrorDetails: appAuthDetails(domain: 'NSURLErrorDomain'),
      );
      await expectLater(
        repo.refreshToken(),
        throwsA(isA<ClaveDiscoveryFailedError>()),
      );
      expect(storage.values['refresh'], 'rt');
      expect(storage.values['access'], 'at');
    });

    test('a rejected refresh token ends the session', () async {
      storage.values['refresh'] = 'rt';
      storage.values['access'] = 'at';
      appAuth.tokenThrows = FlutterAppAuthPlatformException(
        code: 'token_failed',
        message: 'refused',
        platformErrorDetails: appAuthDetails(
          error: FlutterAppAuthOAuthError.invalidGrant,
        ),
      );
      expect(await repo.refreshToken(), isNull);
      expect(storage.values['refresh'], isNull);
      expect(storage.values['access'], isNull);
    });

    test('no stored refresh token yields null without a call', () async {
      expect(await repo.refreshToken(), isNull);
    });
  });
}
