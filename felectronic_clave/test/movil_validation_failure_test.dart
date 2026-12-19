import 'package:felectronic_clave/felectronic_clave.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'helpers/fake_app_auth.dart';
import 'helpers/fake_gateway.dart';
import 'helpers/fake_token_storage.dart';

void main() {
  late FakeAppAuth appAuth;
  late FakeTokenStorage storage;

  setUp(() {
    appAuth = FakeAppAuth();
    storage = FakeTokenStorage();
  });

  group('Cl@ve Movil failures are classified by what the service said', () {
    ClaveRepository repoAnswering(int status, String body) => ClaveRepository(
      fakeGateway.copyWithMovil(),
      appAuth: appAuth,
      storage: storage,
      httpClient: ClaveHttpClient(
        MockClient((_) async => http.Response(body, status)),
      ),
    );

    test('an expired request is read out of error_description', () async {
      final r = repoAnswering(
        400,
        '{"error":"invalid_grant","error_description":'
        '"La petición Clave Móvil ha expirado. "}',
      );
      await expectLater(
        r.validateNotificationCode(
          session: const ClaveMobileSession(
            token: 'tok',
            verificationCode: '1234',
            document: '12345678Z',
          ),
        ),
        throwsA(isA<ClaveSessionExpiredError>()),
      );
    });

    test('still waiting is still waiting', () async {
      final r = repoAnswering(403, '');
      await expectLater(
        r.validateNotificationCode(
          session: const ClaveMobileSession(
            token: 'tok',
            verificationCode: '1234',
            document: '12345678Z',
          ),
        ),
        throwsA(isA<ClaveIdleError>()),
      );
    });
  });

  /// A logout that leaves the session on the device because the network was
  /// down is not a logout.
  test(
    'logout clears the device even when the server cannot be told',
    () async {
      final offline = ClaveRepository(
        fakeGateway,
        appAuth: appAuth,
        storage: storage,
        httpClient: ClaveHttpClient(
          MockClient((_) async => throw http.ClientException('offline')),
        ),
      );
      storage.values['access'] = 'at';
      storage.values['refresh'] = 'rt';

      await offline.logout();

      expect(storage.values['access'], isNull);
      expect(storage.values['refresh'], isNull);
    },
  );
}
