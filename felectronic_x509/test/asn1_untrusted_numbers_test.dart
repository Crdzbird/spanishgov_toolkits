import 'dart:typed_data';

import 'package:felectronic_x509/felectronic_x509.dart';
import 'package:test/test.dart';

import 'helpers/asn1_builders.dart';

void main() {
  group('INTEGER', () {
    test('a huge one takes linear time', () {
      final bytes = tlv(Asn1Tag.integer, List.filled(256 * 1024, 0x5A));
      final watch = Stopwatch()..start();
      expect(Asn1Reader(bytes).readInteger().bitLength, 256 * 1024 * 8 - 1);
      expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
    });

    test('negative values keep their sign', () {
      final reader = Asn1Reader(tlv(Asn1Tag.integer, [0xFF, 0x00]));
      expect(reader.readInteger(), BigInt.from(-256));
    });
  });

  group('OID', () {
    test('the second arc can pass 39 under 2', () {
      expect(decodeOid([0x88, 0x37]), '2.999');
      expect(decodeOid([0x55, 0x04, 0x03]), '2.5.4.3');
      expect(decodeOid([0x2A, 0x86, 0x48]), '1.2.840');
    });

    test('arcs of 128 bits are exact', () {
      final arc = [0x83, ...List.filled(17, 0xFF), 0x7F];
      final largest = (BigInt.one << 128) - BigInt.one;
      expect(decodeOid([0x69, ...arc]), '2.25.$largest');
    });

    test('one that is cut short or absurdly long is refused', () {
      expect(() => decodeOid([0x55, 0x84]), throwsFormatException);
      expect(
        () => decodeOid([0x55, ...List.filled(100, 0xFF), 0x01]),
        throwsFormatException,
      );
    });
  });

  test('a primitive context tag is skipped', () {
    final reader = Asn1Reader(Uint8List.fromList([0x81, 1, 9, 0x02, 1, 5]));
    expect(reader.skipContextTag(2), isFalse);
    expect(reader.skipContextTag(1), isTrue);
    expect(reader.readInteger(), BigInt.from(5));
  });

  test('nested readers keep counting from the start of the buffer', () {
    final outer = Asn1Reader(Uint8List.fromList([0x30, 3, 0x02, 1, 5]));
    final inner = outer.readSequence();
    expect(inner.offset, 2);
    inner.skip();
    expect(inner.hasMore, isFalse);
    expect(outer.offset, 5);
  });
}
