import 'dart:convert';
import 'dart:typed_data';

import 'package:felectronic_triphase/felectronic_triphase.dart';
import 'package:test/test.dart';

void main() {
  final document = Uint8List.fromList(utf8.encode('the document to sign'));
  const certificate = 'Q2VydA';

  group('request bodies', () {
    test('pre-sign carries the operation, format and algorithm', () {
      final body = TriphaseRequests.common(
        certificateBase64: certificate,
        document: document,
        format: SignatureFormat.pades,
        algorithm: SignatureAlgorithm.sha256withRsa,
        extraParams: '',
      );
      expect(TriphaseRequests.preSign(body), startsWith('op=pre&cop=sign'));
      expect(body, contains('format=pades'));
      expect(body, contains('algo=SHA256withRSA'));
      expect(body, contains('cert=$certificate'));
    });

    /// A certificate is usually held as standard base64, whose `+` and `/`
    /// would be misread in the body. The Android implementation rewrites it;
    /// an earlier revision here passed it through untouched.
    test('the certificate is rewritten to the url-safe alphabet', () {
      final body = TriphaseRequests.common(
        certificateBase64: 'MIIB+aa/bb==',
        document: document,
        format: SignatureFormat.cades,
        algorithm: SignatureAlgorithm.sha256withRsa,
        extraParams: '',
      );
      expect(body, contains('cert=MIIB-aa_bb=='));
      expect(body, isNot(contains('+')));
    });

    /// Both platforms always send mode=implicit; it is the default here for
    /// the same reason. The mode decides whether the document is embedded in
    /// the envelope, so omitting it is a different signature.
    test('mode=implicit is what both platforms send', () {
      expect(TriphaseRequests.defaultExtraParams, 'mode=implicit');
    });

    /// Android appends the field only when there is something to send.
    test('params is omitted when empty and present when not', () {
      String bodyWith(String extra) => TriphaseRequests.common(
        certificateBase64: certificate,
        document: document,
        format: SignatureFormat.cades,
        algorithm: SignatureAlgorithm.sha256withRsa,
        extraParams: extra,
      );

      expect(bodyWith(''), isNot(contains('params=')));
      expect(
        bodyWith('mode=implicit'),
        contains('params=${base64.encode(utf8.encode('mode=implicit'))}'),
      );
    });

    /// params keeps the standard alphabet while cert and doc do not: a
    /// genuine asymmetry in the Android implementation, reproduced here.
    test('params stays standard base64 while cert and doc are rewritten', () {
      final body = TriphaseRequests.common(
        certificateBase64: 'a+b/c',
        document: Uint8List.fromList([0xFB, 0xFF, 0xBF]),
        format: SignatureFormat.cades,
        algorithm: SignatureAlgorithm.sha256withRsa,
        extraParams: String.fromCharCodes([0xFB, 0xFF, 0xBF]),
      );
      final params = body.split('params=').last;
      expect(params, isNot(contains('-')));
      expect(body.split('&doc=').last.split('&').first, isNot(contains('+')));
    });
  });
}
