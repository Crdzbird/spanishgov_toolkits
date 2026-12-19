import 'package:felectronic_clave/src/errors/clave_error.dart';
import 'package:flutter/services.dart';
import 'package:flutter_appauth/flutter_appauth.dart';

/// What AppAuth's failures say about a Cl@ve login or refresh.
///
/// The platform code is only the name of the call that failed, so the reason
/// has to be read out of the details.
extension AppAuthFailure on PlatformException {
  static const _refusals = {
    FlutterAppAuthOAuthError.invalidClient,
    FlutterAppAuthOAuthError.unauthorizedClient,
    FlutterAppAuthOAuthError.invalidGrant,
  };

  static const _unreachable = [
    'network',
    'discovery',
    'nsurlerrordomain',
    'unable to resolve host',
    'connection',
    'timed out',
    'timeout',
  ];

  FlutterAppAuthPlatformErrorDetails? get _details => switch (this) {
    FlutterAppAuthPlatformException(:final platformErrorDetails) =>
      platformErrorDetails,
    _ => null,
  };

  /// Whether the server refused the refresh token itself, which ends the
  /// session. Nothing else does.
  bool get isSpentGrant =>
      _details?.error == FlutterAppAuthOAuthError.invalidGrant;

  /// The closest [ClaveError].
  ///
  /// The server's own refusal comes first: its description is free text, and
  /// "Session timeout" does not mean that it was unreachable.
  ClaveError toClaveError() {
    final oauthError = _details?.error;
    final description = _details?.errorDescription;
    if (_refusals.contains(oauthError)) {
      return ClaveRefusedError(
        description ?? 'the identity provider refused: $oauthError',
      );
    }
    if (_unreachable.any(_text.contains)) {
      return const ClaveDiscoveryFailedError();
    }
    return ClaveUnknownError(description ?? oauthError ?? message ?? code);
  }

  String get _text => [
    message,
    _details?.errorDescription,
    _details?.rootCauseDebugDescription,
    _details?.errorDebugDescription,
    _details?.domain,
  ].nonNulls.join(' ').toLowerCase();
}
