import 'package:felectronic_clave/felectronic_clave.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/movil_session.dart';
import 'helpers/scripted_repository.dart';

void main() {
  test('waits while the user has not confirmed, then succeeds', () async {
    final repo = ScriptedRepository([
      const ClaveIdleError(),
      const ClaveIdleError(),
      const ClaveAuthResult(accessToken: 'at'),
    ]);
    final statuses = await ClaveMobilePoller(repo)
        .poll(
          session: movilSession,
          initialDelay: fastPolling,
          interval: fastPolling,
        )
        .toList();

    expect(statuses.whereType<ClavePollWaiting>(), hasLength(2));
    expect(statuses.last, isA<ClavePollSuccess>());
  });

  test('a terminal error stops the loop', () async {
    final repo = ScriptedRepository([const ClaveRefusedError()]);
    final statuses = await ClaveMobilePoller(repo)
        .poll(
          session: movilSession,
          initialDelay: fastPolling,
          interval: fastPolling,
        )
        .toList();

    expect(statuses.single, isA<ClavePollError>());
    expect((statuses.single as ClavePollError).error, isA<ClaveRefusedError>());
    expect(repo.calls, 1);
  });

  test('the loop gives up at the timeout', () async {
    final repo = ScriptedRepository([const ClaveIdleError()]);
    final statuses = await ClaveMobilePoller(repo)
        .poll(
          session: movilSession,
          initialDelay: fastPolling,
          interval: const Duration(milliseconds: 5),
          timeout: const Duration(milliseconds: 30),
        )
        .toList();

    expect(statuses.last, isA<ClavePollError>());
    expect(
      (statuses.last as ClavePollError).error,
      isA<ClaveSessionExpiredError>(),
    );
  });
}
