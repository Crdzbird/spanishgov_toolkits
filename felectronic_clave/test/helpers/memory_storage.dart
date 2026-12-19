import 'package:felectronic_clave/felectronic_clave.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

/// The real [ClaveTokenStorage], over secure storage held in memory.
final class MemoryStorage extends ClaveTokenStorage {
  factory MemoryStorage([Map<String, String>? values]) =>
      MemoryStorage._(values ?? {});

  MemoryStorage._(this.values) : super(_MemorySecureStorage(values));

  /// What is stored, by the suffix of its key, such as `access_token`.
  final Map<String, String> values;
}

class _MemorySecureStorage extends Fake implements FlutterSecureStorage {
  _MemorySecureStorage(this._values);

  static const _prefix = 'felectronic_clave_';
  final Map<String, String> _values;

  String _short(String key) => key.substring(_prefix.length);

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _values[_short(key)];

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _values[_short(key)] = value!;

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _values.remove(_short(key));
}
