import 'package:felectronic_clave/felectronic_clave.dart';

/// The same config with the Cl@ve Movil endpoints filled in.
extension MovilConfig on ClaveConfig {
  ClaveConfig copyWithMovil() => ClaveConfig(
    discoveryUrl: discoveryUrl,
    clientId: clientId,
    redirectUri: redirectUri,
    userInfoUrl: userInfoUrl,
    logoutUrl: logoutUrl,
    claveMobileCreateUrl: 'https://idp.example/claveMovil',
    claveMobileValidateUrl: 'https://idp.example/token',
  );
}

const fakeGateway = ClaveConfig(
  discoveryUrl: 'https://idp.example/.well-known/openid-configuration',
  clientId: 'client',
  redirectUri: 'com.example.app://cb',
  userInfoUrl: 'https://idp.example/userinfo',
  logoutUrl: 'https://idp.example/logout',
);
