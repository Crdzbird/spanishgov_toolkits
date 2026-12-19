import 'dart:convert';

import 'package:felectronic_clave/felectronic_clave.dart';
import 'package:flutter_appauth/flutter_appauth.dart';

const testConfig = ClaveConfig(
  discoveryUrl: 'https://idp.example/.well-known/openid-configuration',
  clientId: 'client',
  redirectUri: 'app://callback',
  userInfoUrl: 'https://idp.example/userinfo',
  logoutUrl: 'https://idp.example/logout',
  claveMobileCreateUrl: 'https://idp.example/create',
  claveMobileValidateUrl: 'https://idp.example/validate',
);

/// A JWT that expires after [life] from now.
String jwt(Duration life, {String name = '12345678Z'}) {
  final exp = DateTime.now().add(life).millisecondsSinceEpoch ~/ 1000;
  final payload = jsonEncode({'exp': exp, 'preferred_username': name});
  return 'h.${base64Url.encode(utf8.encode(payload))}.s';
}

TokenResponse tokens({String? access, String? refresh}) =>
    TokenResponse(access, refresh, null, null, null, null, null);

FlutterAppAuthPlatformException refusal(String error, {String? description}) =>
    FlutterAppAuthPlatformException(
      code: 'token_failed',
      message: 'failed',
      platformErrorDetails: FlutterAppAuthPlatformErrorDetails(
        error: error,
        errorDescription: description,
      ),
    );
