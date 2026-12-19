part of 'clave_error.dart';

/// {@template clave_request_already_sent_error}
/// A Cl@ve Movil notification is already pending for this document.
/// {@endtemplate}
final class ClaveRequestAlreadySentError extends ClaveError {
  /// {@macro clave_request_already_sent_error}
  const ClaveRequestAlreadySentError()
    : super(
        'A notification request has already been sent. '
        'Please wait or reject the previous one.',
      );
}
