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

  group('login failure mapping', () {
    test('a user cancellation is reported as cancelled', () async {
      appAuth.authorizeThrows = FlutterAppAuthUserCancelledException(
        code: 'authorize_and_exchange_code_failed',
        platformErrorDetails: appAuthDetails(),
      );
      await expectLater(
        repo.login(method: ClaveAuthMethod.clavePin),
        throwsA(isA<ClaveAuthCancelledError>()),
      );
    });

    /// The regression this guards: every failure of this call arrives with
    /// code 'authorize_and_exchange_code_failed', because that is the
    /// method name rather than a cause. Matching on it made a wrong client
    /// secret indistinguishable from the user pressing Back.
    test('a genuine failure is NOT reported as cancelled, even though it '
        'carries the same platform code', () async {
      appAuth.authorizeThrows = FlutterAppAuthPlatformException(
        code: 'authorize_and_exchange_code_failed',
        message: 'unauthorized',
        platformErrorDetails: appAuthDetails(
          error: FlutterAppAuthOAuthError.invalidClient,
          description: 'client authentication failed',
        ),
      );
      await expectLater(
        repo.login(method: ClaveAuthMethod.clavePin),
        throwsA(
          isA<ClaveRefusedError>().having(
            (e) => e.message,
            'message',
            'client authentication failed',
          ),
        ),
      );
    });

    test('an unreachable IDP is reported as a discovery failure', () async {
      appAuth.authorizeThrows = FlutterAppAuthPlatformException(
        code: 'authorize_and_exchange_code_failed',
        message: 'Network error',
        platformErrorDetails: appAuthDetails(domain: 'NSURLErrorDomain'),
      );
      await expectLater(
        repo.login(method: ClaveAuthMethod.clavePin),
        throwsA(isA<ClaveDiscoveryFailedError>()),
      );
    });
  });
}
