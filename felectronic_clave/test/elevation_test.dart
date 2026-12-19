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

  group('LOA elevation', () {
    test('a failed elevation restores the previous session', () async {
      storage.values['access'] = 'old-at';
      storage.values['refresh'] = 'old-rt';
      appAuth.authorizeThrows = FlutterAppAuthUserCancelledException(
        code: 'authorize_and_exchange_code_failed',
        platformErrorDetails: appAuthDetails(),
      );
      await expectLater(
        repo.elevateLoaLevel(
          method: ClaveAuthMethod.clavePermanente,
          loa: ClaveLoaLevel.high,
        ),
        throwsA(isA<ClaveAuthCancelledError>()),
      );
      expect(storage.values['access'], 'old-at');
      expect(storage.values['refresh'], 'old-rt');
    });

    /// Now log out and fail a second elevation. Without the cleanup above,
    /// this restored 'old-at': tokens from a session that ended.
    test('a successful elevation leaves no backup for a later failure to '
        'resurrect', () async {
      storage.values['access'] = 'old-at';
      storage.values['refresh'] = 'old-rt';
      appAuth.authorizeReturns = loginTokens(
        access: 'new-at',
        refresh: 'new-rt',
      );
      await repo.elevateLoaLevel(
        method: ClaveAuthMethod.clavePermanente,
        loa: ClaveLoaLevel.high,
      );
      expect(storage.values['b_access'], isNull);
      expect(storage.values['b_refresh'], isNull);

      await repo.logout();
      appAuth
        ..authorizeReturns = null
        ..authorizeThrows = FlutterAppAuthUserCancelledException(
          code: 'authorize_and_exchange_code_failed',
          platformErrorDetails: appAuthDetails(),
        );
      await expectLater(
        repo.elevateLoaLevel(
          method: ClaveAuthMethod.clavePermanente,
          loa: ClaveLoaLevel.high,
        ),
        throwsA(isA<ClaveAuthCancelledError>()),
      );
      expect(storage.values['access'], isNull);
    });
  });
}
