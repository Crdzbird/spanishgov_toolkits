import 'package:felectronic_clave/felectronic_clave.dart';
import 'package:flutter_test/flutter_test.dart';

/// A repository whose validation answers from a scripted queue.
class ScriptedRepository implements ClaveRepository {
  ScriptedRepository(this.script);

  /// Each entry is either a [ClaveAuthResult] to return or a [ClaveError] to
  /// throw.
  final List<Object> script;
  int calls = 0;

  @override
  Future<ClaveAuthResult> validateNotificationCode({
    required ClaveMobileSession session,
  }) async {
    final step = script[calls.clamp(0, script.length - 1)];
    calls++;
    if (step is ClaveAuthResult) return step;
    throw step as ClaveError;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
