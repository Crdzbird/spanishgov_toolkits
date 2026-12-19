import 'package:felectronic_clave/felectronic_clave.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Cl@ve Movil notification API', () {
    test('the response envelope is read back the same way', () {
      const body = {
        'params': [
          {'key': 'token_clave_movil', 'value': 'tok'},
          {'key': 'cod_verificacion', 'value': '1234'},
        ],
      };
      String read(String key) => ClaveKeyValues.read(body, key);
      expect(read(ClaveKeyValues.mobileToken), 'tok');
      expect(read(ClaveKeyValues.verificationCode), '1234');
    });

    test('a flat response is tolerated too', () {
      expect(
        ClaveKeyValues.read({
          'token_clave_movil': 'tok',
        }, ClaveKeyValues.mobileToken),
        'tok',
      );
    });

    test('a missing key reads as empty rather than throwing', () {
      expect(ClaveKeyValues.read(const {}, ClaveKeyValues.mobileToken), '');
    });
  });

  group('identity providers', () {
    /// The gateway treats them as different IDPs and the reference offers
    /// both; collapsing them would silently change which one a caller gets.
    test('STORK and eIDAS are distinct providers', () {
      expect(ClaveAuthMethod.stork.idpValue, 'STORK');
      expect(ClaveAuthMethod.europeanCredential.idpValue, 'EIDAS');
    });

    test('every idp value matches the reference client', () {
      expect(
        {for (final m in ClaveAuthMethod.values) m.name: m.idpValue},
        {
          'clavePin': 'PIN24H',
          'clavePermanente': 'SEGSOC',
          'electronicCertificate': 'AFIRMA',
          'stork': 'STORK',
          'europeanCredential': 'EIDAS',
          'claveMovil': 'CLVMOVIL',
        },
      );
    });
  });
}
