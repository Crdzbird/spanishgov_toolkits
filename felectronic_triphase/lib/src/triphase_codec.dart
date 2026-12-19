import 'dart:convert';
import 'dart:typed_data';

import 'package:felectronic_triphase/src/triphase_exception.dart';

/// Base64 in the two variants this protocol mixes.
///
/// `cert`, `doc` and `session` use the URL-safe alphabet, and `params` the
/// standard one. Both keep their padding, as the Android client does.
abstract final class TriphaseCodec {
  static final _whitespace = RegExp(r'\s');

  /// URL-safe base64, padded.
  static String urlSafe(List<int> bytes) => base64Url.encode(bytes);

  /// Standard base64, padded.
  static String standard(List<int> bytes) => base64.encode(bytes);

  /// Rewrites standard base64 to the URL-safe alphabet.
  static String toUrlSafe(String base64Text) =>
      base64Text.replaceAll('+', '-').replaceAll('/', '_');

  /// Decodes either variant, with or without padding and line breaks.
  static Uint8List decode(String value) {
    final text = value.replaceAll(_whitespace, '');
    try {
      return base64.decode(base64.normalize(text));
    } on FormatException catch (error) {
      throw TriphaseProtocolException(
        'could not decode base64: ${error.message}',
      );
    }
  }

  /// Decodes text: UTF-8 in either variant of base64.
  static String decodeText(String value) {
    try {
      return utf8.decode(decode(value));
    } on FormatException {
      throw const TriphaseProtocolException('the answer is not UTF-8 text');
    }
  }
}
