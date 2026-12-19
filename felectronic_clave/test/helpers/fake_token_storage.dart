import 'package:felectronic_clave/felectronic_clave.dart';
import 'package:flutter_test/flutter_test.dart';

/// Storage held in memory, so the tests never reach the platform keychain.
class FakeTokenStorage extends ClaveTokenStorage {
  final Map<String, String> values = {};

  @override
  Future<void> saveAccessToken(String accessToken) async =>
      values['access'] = accessToken;
  @override
  Future<String?> getAccessToken() async => values['access'];
  @override
  Future<void> deleteAccessToken() async => values.remove('access');

  @override
  Future<void> saveRefreshToken(String refreshToken) async =>
      values['refresh'] = refreshToken;
  @override
  Future<String?> getRefreshToken() async => values['refresh'];
  @override
  Future<void> deleteRefreshToken() async => values.remove('refresh');

  @override
  Future<void> backupTokens() async {
    await clearBackup();
    if (values['access'] != null) values['b_access'] = values['access']!;
    if (values['refresh'] != null) values['b_refresh'] = values['refresh']!;
  }

  @override
  Future<void> restoreBackup() async {
    _restore('access');
    _restore('refresh');
    await clearBackup();
  }

  void _restore(String name) {
    final saved = values['b_$name'];
    values.remove(name);
    if (saved != null) values[name] = saved;
  }

  @override
  Future<void> clearBackup() async {
    values
      ..remove('b_access')
      ..remove('b_refresh');
  }

  @override
  Future<void> saveDocument(String document) async => values['doc'] = document;
  @override
  Future<void> deleteDocument() async => values.remove('doc');
}
