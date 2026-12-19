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

  group('the browser session', () {
    /// Without prompt=login the gateway may answer from an existing session
    /// and hand back a token without the user proving anything.
    ///
    /// Ephemeral means the government gateway neither sees nor leaves behind
    /// a Safari session belonging to the rest of the device.
    test('forces re-authentication and runs ephemeral', () async {
      appAuth.authorizeReturns = loginTokens(access: 'at');
      await repo.login(method: ClaveAuthMethod.clavePin);

      final request = appAuth.lastRequest!;
      expect(request.promptValues, ['login']);
      expect(
        request.externalUserAgent,
        ExternalUserAgent.ephemeralAsWebAuthenticationSession,
      );
      expect(request.allowInsecureConnections, isFalse);
      expect(request.additionalParameters, {'loa': '1', 'idp': 'PIN24H'});
    });

    test('both behaviours can be turned off', () async {
      final plain = ClaveRepository(
        const ClaveConfig(
          discoveryUrl: 'https://idp.example/.well-known/openid-configuration',
          clientId: 'client',
          redirectUri: 'com.example.app://cb',
          userInfoUrl: 'https://idp.example/userinfo',
          logoutUrl: 'https://idp.example/logout',
          preferEphemeralSession: false,
          promptLogin: false,
        ),
        appAuth: appAuth,
        storage: storage,
      );
      appAuth.authorizeReturns = loginTokens(access: 'at');
      await plain.login(method: ClaveAuthMethod.clavePin);

      expect(appAuth.lastRequest!.promptValues, isNull);
      expect(
        appAuth.lastRequest!.externalUserAgent,
        ExternalUserAgent.asWebAuthenticationSession,
      );
    });

    /// The reference client sends `LoaTypes.low.toString()` here, which puts
    /// the literal text "LoaTypes.low" on the wire where a digit belongs.
    test('the default LOA is sent as a number, not an enum name', () async {
      appAuth.authorizeReturns = loginTokens(access: 'at');
      await repo.login(method: ClaveAuthMethod.clavePermanente);
      expect(appAuth.lastRequest!.additionalParameters!['loa'], '1');
    });
  });
}
