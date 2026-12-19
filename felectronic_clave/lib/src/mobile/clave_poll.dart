import 'dart:async';

import 'package:felectronic_clave/src/errors/clave_error.dart';
import 'package:felectronic_clave/src/mobile/clave_poll_status.dart';
import 'package:felectronic_clave/src/models/clave_auth_result.dart';

/// One run of `ClaveMobilePoller.poll`.
///
/// It is driven by a timer rather than written as an `async*` function, which
/// only notices that its listener has left when it next emits. By then it
/// would have sent another request, and perhaps logged in.
final class ClavePoll {
  /// Calls [ask] after [initialDelay] and then every [interval].
  ClavePoll({
    required this.ask,
    required this.initialDelay,
    required this.interval,
    required this.timeout,
  });

  /// Asks whether the user has approved.
  final Future<ClaveAuthResult> Function() ask;

  /// How long to wait before the first time.
  final Duration initialDelay;

  /// How long to wait between two times.
  final Duration interval;

  /// How long to go on for.
  final Duration timeout;

  late final StreamController<ClavePollStatus> _controller = StreamController(
    onListen: _start,
    onCancel: stop,
  );
  final Stopwatch _elapsed = Stopwatch();
  Timer? _next;

  /// What happens, starting when it is listened to.
  Stream<ClavePollStatus> get stream => _controller.stream;

  /// Completes when the run ends, however it does.
  Future<void> get done => _done.future;
  final Completer<void> _done = Completer();

  /// Ends the run without emitting anything else.
  void stop() {
    if (_done.isCompleted) return;
    _done.complete();
    _next?.cancel();
    unawaited(_controller.close());
  }

  void _start() {
    _elapsed.start();
    _next = Timer(initialDelay, _poll);
  }

  Future<void> _poll() async {
    if (_elapsed.elapsed >= timeout) {
      return _finish(const ClavePollError(ClaveSessionExpiredError()));
    }
    final status = await _ask();
    if (_done.isCompleted) return;
    if (status is! ClavePollWaiting) return _finish(status);
    _controller.add(status);
    _next = Timer(interval, _poll);
  }

  Future<ClavePollStatus> _ask() async {
    try {
      return ClavePollSuccess(await ask());
    } on ClaveError catch (e) {
      final isTemporary = e is ClaveIdleError || e is ClaveDiscoveryFailedError;
      return isTemporary
          ? ClavePollWaiting(_elapsed.elapsed.inSeconds)
          : ClavePollError(e);
    }
  }

  void _finish(ClavePollStatus last) {
    _controller.add(last);
    stop();
  }
}
