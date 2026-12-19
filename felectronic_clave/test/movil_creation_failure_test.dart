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

    test('a bad contrast is named as such', () async {
      final r = repoAnswering(
        400,
        '{"messages":[{"details":'
        '"Error de validación en el Dato de Contraste. "}]}',
      );
      await expectLater(
        r.sendNotificationCode(document: '12345678Z', contrast: 'wrong'),
        throwsA(isA<ClaveInvalidContrastError>()),
      );
    });

    /// Matched on a fragment of the service's own long message; the previous
    /// guess looked for "ya existe", which this text never contains.
    test('a pending request is named as such', () async {
      final r = repoAnswering(
        400,
        '{"messages":[{"details":"No ha sido posible generar una nueva '
        'petición de autenticación con Cl@ve Móvil. Por su seguridad, acceda '
        'a la APP Cl@ve de su dispositivo móvil y rechace la petición '
        'pendiente ó espere a que caduque tras un máximo de 5 minutos. "}]}',
      );
      await expectLater(
        r.sendNotificationCode(document: '12345678Z', contrast: '01-01-2030'),
        throwsA(isA<ClaveRequestAlreadySentError>()),
      );
    });

    /// These endpoints answer one question: was this approved. Anything that
    /// is not "wait" or "expired" means it was not.
    test('an unrecognised failure is a refusal, not an unknown', () async {
      final r = repoAnswering(422, 'something the service has never sent');
      await expectLater(
        r.sendNotificationCode(document: '12345678Z', contrast: '01-01-2030'),
        throwsA(isA<ClaveRefusedError>()),
      );
    });
  });
}
