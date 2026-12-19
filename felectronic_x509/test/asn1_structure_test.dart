import 'dart:typed_data';

import 'package:felectronic_x509/felectronic_x509.dart';
import 'package:test/test.dart';

import 'helpers/hex_bytes.dart';

void main() {
  group('Asn1Reader', () {
    test('reads a SEQUENCE', () {
      final inner = hexBytes('0201 2A 0201 07');
      final seq = <int>[0x30, inner.length, ...inner];
      final reader = Asn1Reader(Uint8List.fromList(seq));
      final seqReader = reader.readSequence();
      expect(seqReader.readInteger(), BigInt.from(42));
      expect(seqReader.readInteger(), BigInt.from(7));
      expect(seqReader.hasMore, isFalse);
    });

    /// Context [0] explicit, containing INTEGER 2
    /// A0 03 02 01 02
    test('reads context tag', () {
      final reader = Asn1Reader(hexBytes('A003 020102'));
      final ctx = reader.readContextTag(0);
      expect(ctx, isNotNull);
      final value = ctx!.readInteger();
      expect(value, BigInt.from(2));
    });

    test('skipContextTag returns false when tag does not match', () {
      final reader = Asn1Reader(hexBytes('0201 05'));
      expect(reader.skipContextTag(0), isFalse);
      expect(reader.readInteger(), BigInt.from(5));
    });

    test('handles multi-byte length (0x81)', () {
      final value = List.filled(130, 0);
      final data = <int>[0x04, 0x81, 130, ...value];
      final reader = Asn1Reader(Uint8List.fromList(data));
      final octets = reader.readOctetString();
      expect(octets.length, 130);
    });

    test('handles multi-byte length (0x82)', () {
      final value = List.filled(300, 0xAA);
      final data = <int>[0x04, 0x82, 0x01, 0x2C, ...value];
      final reader = Asn1Reader(Uint8List.fromList(data));
      final octets = reader.readOctetString();
      expect(octets.length, 300);
    });

    test('peekTag does not advance offset', () {
      final reader = Asn1Reader(hexBytes('0201 05'));
      expect(reader.peekTag(), 0x02);
      expect(reader.peekTag(), 0x02);
      expect(reader.readInteger(), BigInt.from(5));
    });

    test('readObject returns correct Asn1Object properties', () {
      final reader = Asn1Reader(hexBytes('0403 010203'));
      final obj = reader.readObject();
      expect(obj.tag, Asn1Tag.octetString);
      expect(obj.bytes, [1, 2, 3]);
      expect(obj.headerLength, 2);
      expect(obj.totalLength, 5);
      expect(obj.isConstructed, isFalse);
      expect(obj.isContextTag, isFalse);
    });

    test('isConstructed for SEQUENCE tag', () {
      final reader = Asn1Reader(hexBytes('3003 020105'));
      final obj = reader.readObject();
      expect(obj.isConstructed, isTrue);
    });

    test('context tag properties', () {
      final reader = Asn1Reader(hexBytes('A003 020105'));
      final obj = reader.readObject();
      expect(obj.isContextTag, isTrue);
      expect(obj.contextTagNumber, 0);
    });
  });
}
