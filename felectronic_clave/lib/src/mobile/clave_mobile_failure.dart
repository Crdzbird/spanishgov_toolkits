import 'package:felectronic_clave/src/errors/clave_error.dart';
import 'package:felectronic_clave/src/network/clave_api_exception.dart';

/// What the Cl@ve Movil services mean by a failure.
///
/// The status is not enough: a wrong contrast and a pending request are both
/// 4xx, told apart by the message. Only a distinctive part of each message is
/// matched, so that a change of punctuation does not matter.
extension ClaveMobileFailure on ClaveApiException {
  static const _messages = {
    'dato de contraste': ClaveInvalidContrastError(),
    'rechace la petición pendiente': ClaveRequestAlreadySentError(),
    'ha expirado': ClaveSessionExpiredError(),
  };

  static const _statuses = {
    401: ClaveRefusedError(),
    403: ClaveIdleError(),
    408: ClaveSessionExpiredError(),
    409: ClaveRequestAlreadySentError(),
  };

  /// The matching [ClaveError].
  ///
  /// These services answer one question, whether the request was approved, so
  /// what is neither "wait" nor "expired" is a refusal.
  ClaveError toClaveError() {
    final text = body.toLowerCase();
    for (final MapEntry(key: fragment, value: error) in _messages.entries) {
      if (text.contains(fragment)) return error;
    }
    return _statuses[statusCode] ??
        ClaveRefusedError(body.isEmpty ? null : body);
  }
}
