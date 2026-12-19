import 'dart:convert';
import 'dart:typed_data';

import 'package:felectronic_triphase/src/signature_algorithm.dart';
import 'package:felectronic_triphase/src/signature_format.dart';
import 'package:felectronic_triphase/src/triphase_codec.dart';
import 'package:felectronic_triphase/src/triphase_exception.dart';

/// Builds the request bodies the service expects, and reads its last answer.
abstract final class TriphaseRequests {
  /// The extra parameters both platforms send. The mode includes the document
  /// in the signature, so leaving it out asks for a different one.
  static const defaultExtraParams = 'mode=implicit';

  /// The prefix the service puts on a successful post-sign response.
  static const okPrefix = 'OK NEWID=';

  /// Joins a certificate chain into the single `cert` value, leaf first.
  static String certificateChain(Iterable<List<int>> chain) =>
      chain.map(base64.encode).join(',');

  /// The fields that are the same in both requests.
  ///
  /// They hold the whole document, so build them once for the two.
  static String common({
    required String certificateBase64,
    required Uint8List document,
    required SignatureFormat format,
    required SignatureAlgorithm algorithm,
    required String extraParams,
  }) {
    final fields = StringBuffer('cop=sign&format=')
      ..write(format.wireName)
      ..write('&algo=')
      ..write(algorithm.wireName)
      ..write('&cert=')
      ..write(TriphaseCodec.toUrlSafe(certificateBase64))
      ..write('&doc=')
      ..write(TriphaseCodec.urlSafe(document));
    if (extraParams.isNotEmpty) {
      fields
        ..write('&params=')
        ..write(TriphaseCodec.standard(utf8.encode(extraParams)));
    }
    return fields.toString();
  }

  /// The pre-sign body, which asks the service what to sign.
  static String preSign(String common) => 'op=pre&$common';

  /// The post-sign body, which returns the signed [session].
  static String postSign(String common, {required String session}) =>
      'op=post&$common&session=${TriphaseCodec.urlSafe(utf8.encode(session))}';

  /// Extracts the signature from a post-sign response body, which is the plain
  /// text `OK NEWID=` and then base64.
  ///
  /// Throws [TriphaseServiceException] for any other answer, an `OK` with no
  /// signature included.
  static Uint8List decodePostSignResult(String body) {
    final text = body.trim();
    if (!text.startsWith(okPrefix) || text.length == okPrefix.length) {
      throw TriphaseServiceException(
        'post-sign was rejected: $text',
        body: text,
      );
    }
    return TriphaseCodec.decode(text.substring(okPrefix.length));
  }
}
