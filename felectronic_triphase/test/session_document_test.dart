import 'dart:convert';
import 'dart:typed_data';

import 'package:felectronic_triphase/felectronic_triphase.dart';
import 'package:test/test.dart';

import 'helpers/fake_service.dart';

void main() {
  group('session', () {
    test('decodes the payload rather than handing back its base64', () {
      final payload = utf8.encode('sign me');
      final session = TriphaseSession.parse(sessionXml(base64.encode(payload)));
      expect(session.payloadToSign, payload);
    });

    test('attaches the signature beside PRE, not at the document root', () {
      final session = TriphaseSession.parse(
        sessionXml(base64.encode(utf8.encode('sign me'))),
      )..attachSignature(Uint8List.fromList([1, 2, 3]));

      final xml = session.toXmlString();
      expect(
        xml,
        contains('<param n="PK1">${base64.encode([1, 2, 3])}</param>'),
      );
      expect(
        RegExp('<firma>.*PK1.*</firma>', dotAll: true).hasMatch(xml),
        isTrue,
        reason: 'PK1 must sit beside PRE for the service to pair them',
      );
    });

    test('carries the service state through untouched', () {
      final session = TriphaseSession.parse(
        sessionXml(base64.encode(utf8.encode('x'))),
      )..attachSignature(Uint8List.fromList([7]));
      expect(
        session.toXmlString(),
        contains('<param n="NEED_PRE">true</param>'),
      );
    });

    test('refuses to sign twice', () {
      final session = TriphaseSession.parse(
        sessionXml(base64.encode(utf8.encode('x'))),
      )..attachSignature(Uint8List.fromList([1]));
      expect(
        () => session.attachSignature(Uint8List.fromList([2])),
        throwsA(isA<TriphaseProtocolException>()),
      );
    });

    test('a session with no PRE is an error, not an empty payload', () {
      final session = TriphaseSession.parse('<xml><firmas/></xml>');
      expect(
        () => session.payloadToSign,
        throwsA(isA<TriphaseProtocolException>()),
      );
    });

    test('malformed XML is reported as such', () {
      expect(
        () => TriphaseSession.parse('<xml><unclosed>'),
        throwsA(isA<TriphaseProtocolException>()),
      );
      expect(
        () => TriphaseSession.parse('   '),
        throwsA(isA<TriphaseProtocolException>()),
      );
    });
  });
}
