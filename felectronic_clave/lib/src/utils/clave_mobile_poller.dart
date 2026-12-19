import 'dart:async';

import 'package:felectronic_clave/src/clave_repository.dart';
import 'package:felectronic_clave/src/errors/clave_error.dart';
import 'package:felectronic_clave/src/mobile/clave_poll.dart';
import 'package:felectronic_clave/src/mobile/clave_poll_status.dart';
import 'package:felectronic_clave/src/models/clave_mobile_session.dart';

export 'package:felectronic_clave/src/mobile/clave_poll_status.dart';

/// {@template clave_mobile_poller}
/// Stream-based polling for Cl@ve Movil validation.
///
/// ```dart
/// final poller = ClaveMobilePoller(repository);
/// await for (final status in poller.poll(session: session)) {
///   switch (status) {
///     case ClavePollWaiting(:final elapsedSeconds):
///       print('Waiting... ${elapsedSeconds}s');
///     case ClavePollSuccess(:final result):
///       print('Authenticated: ${result.accessToken}');
///     case ClavePollError(:final error):
///       print('Failed: ${error.message}');
///   }
/// }
/// ```
/// {@endtemplate}
class ClaveMobilePoller {
  /// Creates a poller backed by the given repository.
  ClaveMobilePoller(this._repository);

  final ClaveRepository _repository;
  final Set<ClavePoll> _active = {};

  /// Polls for Cl@ve Movil validation.
  ///
  /// Emits [ClavePollWaiting] while the user hasn't confirmed yet,
  /// [ClavePollSuccess] on successful authentication, or [ClavePollError] on
  /// terminal failure. The stream completes after success, error, or
  /// [timeout], which gives a [ClaveSessionExpiredError].
  ///
  /// Losing the connection is not terminal: it keeps trying until [timeout].
  /// Cancelling the subscription stops it at once, as [cancel] does.
  Stream<ClavePollStatus> poll({
    required ClaveMobileSession session,
    Duration initialDelay = const Duration(seconds: 20),
    Duration interval = const Duration(seconds: 5),
    Duration timeout = const Duration(minutes: 5),
  }) {
    final poll = ClavePoll(
      ask: () => _repository.validateNotificationCode(session: session),
      initialDelay: initialDelay,
      interval: interval,
      timeout: timeout,
    );
    _active.add(poll);
    unawaited(poll.done.whenComplete(() => _active.remove(poll)));
    return poll.stream;
  }

  /// Cancels every poll started by this poller.
  void cancel() => _active.toList().forEach((poll) => poll.stop());
}
