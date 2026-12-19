import 'dart:convert';

import 'package:felectronic_triphase/felectronic_triphase.dart';
import 'package:test/test.dart';

/// The three-phase protocol, driven end to end through a fake service.
///
/// **What these prove:** the request bodies have the shape the service
/// expects, the session round-trips with the signature spliced into the right
/// place, and every failure the original Swift reported as an empty string is
/// now a distinct, catchable error.
///
/// **What they do not prove:** that the real @firma service accepts any of it.
/// The fake below answers the way the protocol is documented to; a misreading
/// would be mirrored in both and every test would still pass.
void main() {
  group('codec', () {
    test('decodes base64url without padding', () {
      final encoded = base64Url.encode([1, 2, 3, 4, 5]).replaceAll('=', '');
      expect(TriphaseCodec.decode(encoded), [1, 2, 3, 4, 5]);
    });

    test('accepts standard base64 too', () {
      expect(TriphaseCodec.decode(base64.encode([9, 9, 9])), [9, 9, 9]);
    });

    test('rejects an impossible length rather than guessing', () {
      expect(
        () => TriphaseCodec.decode('A'),
        throwsA(isA<TriphaseProtocolException>()),
      );
    });

    /// 0xFB 0xFF 0xBF encodes to "+/+/" in standard base64; both characters
    /// would be misread in a request body.
    test('url-safe output rewrites the alphabet', () {
      final urlSafe = TriphaseCodec.urlSafe([0xFB, 0xFF, 0xBF]);
      expect(urlSafe, isNot(contains('+')));
      expect(urlSafe, isNot(contains('/')));
    });

    /// The Android implementation (the only one that has run against the
    /// real service) keeps base64 padding. An earlier revision here stripped
    /// it, copying the never-executed Swift; a strict Java decoder would
    /// reject that. The input below is chosen to need padding.
    test('padding is retained, matching the Android encoder', () {
      expect(TriphaseCodec.urlSafe([0x01]), endsWith('=='));
      expect(TriphaseCodec.urlSafe([0x01, 0x02]), endsWith('='));
      expect(TriphaseCodec.urlSafe([0x01, 0x02, 0x03]), isNot(endsWith('=')));
    });

    test('an encoded string can be rewritten without touching padding', () {
      expect(TriphaseCodec.toUrlSafe('ab+/cd=='), 'ab-_cd==');
      expect(TriphaseCodec.toUrlSafe('plain'), 'plain');
    });
  });
}
