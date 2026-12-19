import 'package:felectronic_clave/felectronic_clave.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('failure bodies', () {
    test('the notification API reports through messages[].details', () async {
      final client = ClaveHttpClient(
        MockClient(
          (_) async => http.Response(
            '{"messages":[{"alias":null,"message":null,"type":null,'
            '"details":"Error de validación en el Dato de Contraste. "}]}',
            400,
          ),
        ),
      );
      await expectLater(
        client.createNotificationCode(
          url: 'https://x/claveMovil',
          clientId: 'c',
          document: '12345678Z',
          contrast: 'wrong',
        ),
        throwsA(
          isA<ClaveApiException>().having(
            (e) => e.body,
            'body',
            'Error de validación en el Dato de Contraste. ',
          ),
        ),
      );
    });

    /// The validate endpoint is Keycloak and uses a different shape entirely.
    /// An earlier revision read only the messages[] shape, so every failure
    /// from validation arrived unparsed and could not be classified.
    ///
    /// The description alone, not the whole JSON envelope: this is the
    /// text a caller may show, so leaving it wrapped in braces and field
    /// names would be a worse message. Classification happens to survive
    /// either way, since it substring-matches.
    test('Keycloak reports through error_description', () async {
      final client = ClaveHttpClient(
        MockClient(
          (_) async => http.Response(
            '{"error":"invalid_grant","error_description":'
            '"La petición Clave Móvil ha expirado. "}',
            400,
          ),
        ),
      );
      await expectLater(
        client.validateNotificationCode(
          url: 'https://x/token',
          clientId: 'c',
          nif: '12345678Z',
          tokenClaveMovil: 'tok',
        ),
        throwsA(
          isA<ClaveApiException>().having(
            (e) => e.body,
            'body',
            'La petición Clave Móvil ha expirado. ',
          ),
        ),
      );
    });
  });
}
