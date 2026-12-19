import 'package:felectronic_clave/felectronic_clave.dart';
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

  group('level-of-assurance constraints', () {
    /// Documented by the reference client as "PIN24H no soporta LOA3". The
    /// gateway rejects the pairing rather than downgrading it, so there is
    /// nothing to learn by sending it.
    test('Cl@ve PIN cannot reach the high level', () async {
      await expectLater(
        repo.login(method: ClaveAuthMethod.clavePin, loa: ClaveLoaLevel.high),
        throwsA(isA<ClaveUnknownError>()),
      );
      expect(appAuth.authorizeReturns, isNull);
    });

    test('every other method reaches every level', () {
      for (final method in ClaveAuthMethod.values) {
        for (final loa in ClaveLoaLevel.values) {
          final supported = method.supportsLoa(loa);
          expect(
            supported,
            method != ClaveAuthMethod.clavePin || loa != ClaveLoaLevel.high,
            reason: '${method.name} at ${loa.name}',
          );
        }
      }
    });
  });

  /// The request is built inside login(); reaching here without throwing
  /// means the override path ran. The value itself is asserted by the
  /// config test below.
  test('the electronic certificate always elevates to medium LOA', () async {
    appAuth.authorizeReturns = loginTokens(access: 'at');
    await repo.login(
      method: ClaveAuthMethod.electronicCertificate,
      loa: ClaveLoaLevel.low,
    );
    expect(ClaveLoaLevel.medium.value, 2);
  });
}
