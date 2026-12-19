import 'package:felectronic_clave/src/errors/clave_error.dart';
import 'package:felectronic_clave/src/models/clave_auth_result.dart';

part 'clave_poll_error.dart';
part 'clave_poll_success.dart';
part 'clave_poll_waiting.dart';

/// Status emitted by `ClaveMobilePoller.poll`.
sealed class ClavePollStatus {
  const ClavePollStatus();
}
