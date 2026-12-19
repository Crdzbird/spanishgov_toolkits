import 'package:felectronic_clave/src/config/clave_config.dart';
import 'package:felectronic_clave/src/errors/clave_error.dart';
import 'package:felectronic_clave/src/mobile/clave_mobile_login.dart';
import 'package:felectronic_clave/src/models/clave_auth_method.dart';
import 'package:felectronic_clave/src/models/clave_auth_result.dart';
import 'package:felectronic_clave/src/models/clave_loa_level.dart';
import 'package:felectronic_clave/src/models/clave_mobile_session.dart';
import 'package:felectronic_clave/src/network/clave_http_client.dart';
import 'package:felectronic_clave/src/session/clave_login.dart';
import 'package:felectronic_clave/src/session/clave_session_manager.dart';
import 'package:felectronic_clave/src/storage/clave_token_storage.dart';
import 'package:felectronic_clave/src/utils/jwt_parser.dart';
import 'package:flutter_appauth/flutter_appauth.dart';

part 'clave_repository_mobile.dart';
part 'clave_repository_session.dart';

/// {@template clave_repository}
/// Logs in with Cl@ve and keeps the session.
///
/// ```dart
/// final repo = ClaveRepository(config);
/// final result = await repo.login(method: ClaveAuthMethod.clavePin);
/// print(result.accessToken);
/// ```
/// {@endtemplate}
class ClaveRepository with _ClaveRepositorySession, _ClaveRepositoryMobile {
  /// {@macro clave_repository}
  ClaveRepository(
    this.config, {
    FlutterAppAuth? appAuth,
    ClaveTokenStorage? storage,
    ClaveHttpClient? httpClient,
  }) : _storage = storage ?? ClaveTokenStorage(),
       _httpClient = httpClient ?? ClaveHttpClient(),
       _login = ClaveLogin(config, appAuth ?? const FlutterAppAuth()) {
    _session = ClaveSessionManager(
      config,
      appAuth ?? const FlutterAppAuth(),
      _storage,
      _httpClient,
    );
  }

  @override
  final ClaveConfig config;
  final ClaveLogin _login;
  @override
  final ClaveTokenStorage _storage;
  @override
  final ClaveHttpClient _httpClient;
  @override
  late final ClaveSessionManager _session;

  /// Authenticates in the browser with the specified Cl@ve [method].
  ///
  /// [loa] overrides [ClaveConfig.defaultLoa], except for
  /// [ClaveAuthMethod.electronicCertificate], which is always
  /// [ClaveLoaLevel.medium].
  ///
  /// Throws [ClaveAuthCancelledError] if the user cancels, and
  /// [ClaveDiscoveryFailedError] if the IDP is unreachable.
  Future<ClaveAuthResult> login({
    required ClaveAuthMethod method,
    ClaveLoaLevel? loa,
  }) async => _session.start(await _login.run(method, loa));

  /// Re-authenticates with a higher LOA level.
  ///
  /// If that fails, the session is left as it was.
  Future<ClaveAuthResult> elevateLoaLevel({
    required ClaveAuthMethod method,
    required ClaveLoaLevel loa,
  }) async {
    await _storage.backupTokens();
    try {
      final result = await login(method: method, loa: loa);
      await _storage.clearBackup();
      return result;
    } on Object {
      await _storage.restoreBackup();
      rethrow;
    }
  }

  /// Extracts the NIF from the given JWT [token].
  String getNifFromToken(String token) => JwtParser.getNif(token);

  /// Releases resources held by the HTTP client.
  void dispose() => _httpClient.close();
}
