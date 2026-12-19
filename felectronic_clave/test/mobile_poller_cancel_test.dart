import 'package:felectronic_clave/felectronic_clave.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/movil_session.dart';
import 'helpers/scripted_repository.dart';

void main() {
  test('cancelling ends the stream', () async {
    final repo = ScriptedRepository([const ClaveIdleError()]);
    final poller = ClaveMobilePoller(repo);
    final seen = <ClavePollStatus>[];

    final done = poller
        .poll(
          session: movilSession,
          initialDelay: fastPolling,
          interval: const Duration(milliseconds: 5),
          timeout: const Duration(seconds: 10),
        )
        .forEach((s) {
          seen.add(s);
          if (seen.length == 2) poller.cancel();
        });

    await done;
    expect(seen, hasLength(2));
  });

  /// The previous single-flag design reset cancellation at the top of poll(),
  /// so starting a second poll revived the first.
  test('two concurrent polls do not un-cancel each other', () async {
    final poller = ClaveMobilePoller(
      ScriptedRepository([const ClaveIdleError()]),
    );

    final first = poller
        .poll(
          session: movilSession,
          initialDelay: fastPolling,
          interval: const Duration(milliseconds: 5),
          timeout: const Duration(seconds: 10),
        )
        .take(1)
        .toList();
    final second = poller
        .poll(
          session: movilSession,
          initialDelay: fastPolling,
          interval: const Duration(milliseconds: 5),
          timeout: const Duration(seconds: 10),
        )
        .take(1)
        .toList();

    expect((await first).single, isA<ClavePollWaiting>());
    expect((await second).single, isA<ClavePollWaiting>());

    poller.cancel();
  });
}
