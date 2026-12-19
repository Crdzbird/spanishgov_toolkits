import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_test/flutter_test.dart';

class ScriptedAppAuth extends Fake implements FlutterAppAuth {
  final requests = <TokenRequest>[];
  Future<TokenResponse> Function()? onToken;
  AuthorizationTokenResponse? onLogin;

  @override
  Future<TokenResponse> token(TokenRequest request) {
    requests.add(request);
    return onToken!();
  }

  @override
  Future<AuthorizationTokenResponse> authorizeAndExchangeCode(
    AuthorizationTokenRequest request,
  ) async {
    requests.add(request);
    return onLogin!;
  }
}
