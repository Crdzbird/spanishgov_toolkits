import 'dart:convert';
import 'dart:typed_data';

import 'package:felectronic_triphase/src/session_parameter.dart';
import 'package:felectronic_triphase/src/triphase_codec.dart';
import 'package:felectronic_triphase/src/triphase_exception.dart';

/// The session document the service returns from pre-sign and expects back at
/// post-sign.
///
/// Its shape is a tree of `<param n="...">` elements. `PRE` holds the bytes to
/// sign, as base64, and `PK1` is where the signature of each goes. The rest is
/// the service's own state.
///
/// The document is kept as text. A signature is inserted into it, and not a
/// character of the rest changes, since the service is handed it back as its
/// own.
class TriphaseSession {
  TriphaseSession._(this._xml, this._payloads, {required this.hasSignature});

  /// Parses a session document.
  ///
  /// Throws [TriphaseProtocolException] if it is empty or not valid XML.
  factory TriphaseSession.parse(String xml) {
    if (xml.trim().isEmpty) {
      throw const TriphaseProtocolException('the session document was empty');
    }
    final parameters = readSessionParameters(xml);
    return TriphaseSession._(
      xml,
      parameters.where((parameter) => parameter.name == 'PRE').toList(),
      hasSignature: parameters.any((parameter) => parameter.name == 'PK1'),
    );
  }

  final List<SessionParameter> _payloads;
  String _xml;

  /// Whether the session carries a signature.
  bool hasSignature;

  /// Everything the service wants signed, usually one payload.
  ///
  /// Throws [TriphaseProtocolException] if there is nothing, or if a payload is
  /// empty.
  List<Uint8List> get payloadsToSign {
    if (_payloads.isEmpty) {
      throw const TriphaseProtocolException(
        'the session document has no PRE parameter, '
        'so there is nothing to sign',
      );
    }
    if (_payloads.any((payload) => payload.text.trim().isEmpty)) {
      throw const TriphaseProtocolException('the PRE parameter was empty');
    }
    return [
      for (final payload in _payloads) TriphaseCodec.decode(payload.text),
    ];
  }

  /// The first of [payloadsToSign].
  Uint8List get payloadToSign => payloadsToSign.first;

  /// Attaches the signature of a session with one payload.
  void attachSignature(Uint8List signature) => attachSignatures([signature]);

  /// Attaches a signature of each of [payloadsToSign], in the same order.
  void attachSignatures(List<Uint8List> signatures) {
    if (hasSignature) {
      throw const TriphaseProtocolException(
        'this session already carries a signature',
      );
    }
    if (signatures.length != payloadsToSign.length) {
      throw TriphaseProtocolException(
        'the session needs ${_payloads.length} signatures, '
        'not ${signatures.length}',
      );
    }
    final signed = StringBuffer();
    var copied = 0;
    for (final (index, payload) in _payloads.indexed) {
      signed
        ..write(_xml.substring(copied, payload.end))
        ..write(
          '\n<param n="PK1">${base64.encode(signatures[index])}</param>\n',
        );
      copied = payload.end;
    }
    _xml = (signed..write(_xml.substring(copied))).toString();
    hasSignature = true;
  }

  /// The document as text, for the post-sign request.
  String toXmlString() => _xml;
}
