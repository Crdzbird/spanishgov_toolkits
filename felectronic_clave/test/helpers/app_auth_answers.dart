import 'package:flutter_appauth/flutter_appauth.dart';

/// A token response carrying only the fields these tests care about.
///
/// The real constructor takes eight positional arguments; naming the two that
/// matter keeps the intent of each test visible.
AuthorizationTokenResponse loginTokens({String? access, String? refresh}) =>
    AuthorizationTokenResponse(
      access,
      refresh,
      null,
      null,
      null,
      null,
      null,
      null,
    );

FlutterAppAuthPlatformErrorDetails appAuthDetails({
  String? error,
  String? description,
  String? domain,
}) => FlutterAppAuthPlatformErrorDetails(
  error: error,
  errorDescription: description,
  domain: domain,
);
