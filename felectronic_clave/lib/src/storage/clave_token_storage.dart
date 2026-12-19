import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// {@template clave_token_storage}
/// Secure token storage for Cl@ve authentication.
///
/// Wraps [FlutterSecureStorage] to persist access and refresh tokens
/// encrypted on the device.
/// {@endtemplate}
class ClaveTokenStorage {
  /// Creates a token storage with the given [FlutterSecureStorage] instance.
  ClaveTokenStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _accessTokenKey = 'felectronic_clave_access_token';
  static const _refreshTokenKey = 'felectronic_clave_refresh_token';
  static const _backupAccessKey = 'felectronic_clave_backup_access';
  static const _backupRefreshKey = 'felectronic_clave_backup_refresh';
  static const _documentKey = 'felectronic_clave_document';

  /// Saves the [accessToken] to secure storage.
  Future<void> saveAccessToken(String accessToken) =>
      _storage.write(key: _accessTokenKey, value: accessToken);

  /// Reads the stored access token, or `null` if not set.
  Future<String?> getAccessToken() => _storage.read(key: _accessTokenKey);

  /// Deletes the stored access token.
  Future<void> deleteAccessToken() => _storage.delete(key: _accessTokenKey);

  /// Saves the [refreshToken] to secure storage.
  Future<void> saveRefreshToken(String refreshToken) =>
      _storage.write(key: _refreshTokenKey, value: refreshToken);

  /// Reads the stored refresh token, or `null` if not set.
  Future<String?> getRefreshToken() => _storage.read(key: _refreshTokenKey);

  /// Deletes the stored refresh token.
  Future<void> deleteRefreshToken() => _storage.delete(key: _refreshTokenKey);

  /// Backs up the current tokens before attempting a higher LOA login.
  ///
  /// Replaces any previous backup, even when there are no tokens to back up.
  Future<void> backupTokens() async {
    final (access, refresh) = await (getAccessToken(), getRefreshToken()).wait;
    await [
      _put(_backupAccessKey, access),
      _put(_backupRefreshKey, refresh),
    ].wait;
  }

  /// Restores the tokens from the backup, and discards it.
  ///
  /// A token that was not backed up is deleted, so that a failed elevation
  /// from a logged-out state ends logged out.
  Future<void> restoreBackup() async {
    final (access, refresh) = await (
      _storage.read(key: _backupAccessKey),
      _storage.read(key: _backupRefreshKey),
    ).wait;
    await [_put(_accessTokenKey, access), _put(_refreshTokenKey, refresh)].wait;
    await clearBackup();
  }

  /// Discards any stored backup.
  Future<void> clearBackup() => [
    _storage.delete(key: _backupAccessKey),
    _storage.delete(key: _backupRefreshKey),
  ].wait;

  /// Saves the user's document identifier for Cl@ve Movil polling.
  Future<void> saveDocument(String document) =>
      _storage.write(key: _documentKey, value: document);

  /// Reads the stored document identifier.
  Future<String?> getDocument() => _storage.read(key: _documentKey);

  /// Deletes the stored document identifier.
  Future<void> deleteDocument() => _storage.delete(key: _documentKey);

  /// Deletes all tokens and cached data.
  Future<void> clearAll() => [
    deleteAccessToken(),
    deleteRefreshToken(),
    clearBackup(),
    deleteDocument(),
  ].wait;

  Future<void> _put(String key, String? value) => value == null
      ? _storage.delete(key: key)
      : _storage.write(key: key, value: value);
}
