import 'dart:typed_data';

import 'package:felectronic_x509/felectronic_x509.dart';
import 'package:test/test.dart';

import 'helpers/hex_bytes.dart';

void main() {
  group('Asn1Reader', () {
    test('reads a simple INTEGER', () {
      final reader = Asn1Reader(hexBytes('0201 05'));
      final value = reader.readInteger();
      expect(value, BigInt.from(5));
      expect(reader.hasMore, isFalse);
    });

    test('reads a multi-byte INTEGER', () {
      final reader = Asn1Reader(hexBytes('0202 0100'));
      final value = reader.readInteger();
      expect(value, BigInt.from(256));
    });

    test('reads a negative INTEGER', () {
      final reader = Asn1Reader(hexBytes('0201 FF'));
      final value = reader.readInteger();
      expect(value, BigInt.from(-1));
    });

    test('reads an OID (2.5.4.3 = CN)', () {
      final reader = Asn1Reader(hexBytes('0603 550403'));
      final oid = reader.readOid();
      expect(oid, '2.5.4.3');
    });

    /// 1.2.840.113549.1.1.11 (SHA256withRSA)
    /// First byte = 1*40+2 = 42 = 0x2A
    /// 840 = 0x348 -> 86 48
    /// 113549 = 0x1BB8D -> 86 F7 0D
    /// Then 01 01 0B
    test('reads an OID with multi-byte component', () {
      final reader = Asn1Reader(hexBytes('0609 2A864886F70D01010B'));
      final oid = reader.readOid();
      expect(oid, '1.2.840.113549.1.1.11');
    });

    test('reads a PrintableString', () {
      final reader = Asn1Reader(hexBytes('1302 5553'));
      final value = reader.readString();
      expect(value, 'US');
    });

    test('reads a UTF8String', () {
      final reader = Asn1Reader(hexBytes('0C04 54657374'));
      final value = reader.readString();
      expect(value, 'Test');
    });

    test('reads UTCTime', () {
      final ascii = '250101000000Z'.codeUnits;
      final data = <int>[0x17, ascii.length, ...ascii];
      final reader = Asn1Reader(Uint8List.fromList(data));
      final dt = reader.readTime();
      expect(dt, DateTime.utc(2025));
    });

    test('reads GeneralizedTime', () {
      final ascii = '20300101120000Z'.codeUnits;
      final data = <int>[0x18, ascii.length, ...ascii];
      final reader = Asn1Reader(Uint8List.fromList(data));
      final dt = reader.readTime();
      expect(dt, DateTime.utc(2030, 1, 1, 12));
    });

    test('reads a BIT STRING', () {
      final reader = Asn1Reader(hexBytes('0302 00FF'));
      final bits = reader.readBitString();
      expect(bits, [0xFF]);
    });

    test('reads an OCTET STRING', () {
      final reader = Asn1Reader(hexBytes('0403 010203'));
      final octets = reader.readOctetString();
      expect(octets, [1, 2, 3]);
    });
  });
}
