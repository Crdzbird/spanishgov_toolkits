import 'package:felectronic_clave/src/config/clave_config.dart';
import 'package:flutter_appauth/flutter_appauth.dart';

/// How AppAuth finds the gateway.
extension ClaveService on ClaveConfig {
  /// The endpoints, if the configuration names them both.
  AuthorizationServiceConfiguration? get serviceConfiguration =>
      switch ((authorizationUrl, tokenUrl)) {
        (final String authorization, final String token) =>
          AuthorizationServiceConfiguration(
            authorizationEndpoint: authorization,
            tokenEndpoint: token,
            endSessionEndpoint: logoutUrl,
          ),
        _ => null,
      };

  /// The discovery document, which AppAuth fetches every time it is given one.
  String? get discoveryUrlIfNeeded =>
      serviceConfiguration == null ? discoveryUrl : null;
}
