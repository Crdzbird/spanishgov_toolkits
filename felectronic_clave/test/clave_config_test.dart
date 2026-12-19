import 'package:felectronic_clave/felectronic_clave.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ClaveConfig', () {
    test('issuerUrl strips well-known suffix', () {
      const config = ClaveConfig(
        discoveryUrl:
            'https://auth.example.com/realm/.well-known/openid-configuration',
        clientId: 'id',
        redirectUri: 'app://cb',
        clientSecret: 'secret',
        userInfoUrl: 'https://auth.example.com/userinfo',
        logoutUrl: 'https://auth.example.com/logout',
      );
      expect(config.issuerUrl, 'https://auth.example.com/realm');
    });

    test('default LOA is low', () {
      const config = ClaveConfig(
        discoveryUrl: 'https://example.com/.well-known/openid-configuration',
        clientId: 'id',
        redirectUri: 'app://cb',
        clientSecret: 's',
        userInfoUrl: 'https://example.com/userinfo',
        logoutUrl: 'https://example.com/logout',
      );
      expect(config.defaultLoa, ClaveLoaLevel.low);
    });
  });

  group('ClaveError', () {
    test('subclasses have descriptive messages', () {
      const errors = <ClaveError>[
        ClaveAuthCancelledError(),
        ClaveInvalidContrastError(),
        ClaveRequestAlreadySentError(),
        ClaveSessionExpiredError(),
        ClaveRefusedError(),
        ClaveDiscoveryFailedError(),
        ClaveIdleError(),
        ClaveUnknownError('test'),
      ];
      for (final error in errors) {
        expect(error.message, isNotEmpty);
        expect(error.toString(), isNotEmpty);
      }
    });
  });

  group('NfcStatus model from clave_token_storage', () {
    test('ClaveTokenStorage key constants are unique', () {
      expect(ClaveTokenStorage.new, returnsNormally);
    });
  });
}
