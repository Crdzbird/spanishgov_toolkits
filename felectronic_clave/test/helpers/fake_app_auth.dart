import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_test/flutter_test.dart';

/// An AppAuth stand-in that answers with whatever the test sets up.
class FakeAppAuth extends Fake implements FlutterAppAuth {
  Exception? authorizeThrows;
  Exception? tokenThrows;
  AuthorizationTokenResponse? authorizeReturns;
  TokenResponse? tokenReturns;
  AuthorizationTokenRequest? lastRequest;

  @override
  Future<AuthorizationTokenResponse> authorizeAndExchangeCode(
    AuthorizationTokenRequest request,
  ) async {
    lastRequest = request;
    if (authorizeThrows != null) throw authorizeThrows!;
    return authorizeReturns!;
  }

  @override
  Future<TokenResponse> token(TokenRequest request) async {
    if (tokenThrows != null) throw tokenThrows!;
    return tokenReturns!;
  }
}
