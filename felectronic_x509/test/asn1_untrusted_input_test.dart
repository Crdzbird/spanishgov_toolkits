import 'dart:typed_data';

import 'package:felectronic_x509/felectronic_x509.dart';
import 'package:test/test.dart';

Uint8List _tlv(int tag, List<int> value) => Uint8List.fromList([
      tag,
      0x83,
      value.length >> 16,
      value.length >> 8 & 0xFF,
      value.length & 0xFF,
      ...value,
    ]);

String _oid(List<int> bytes) => Asn1Reader.decodeOid(Uint8List.fromList(bytes));

DateTime _time(int tag, String text) =>
    Asn1Reader(_tlv(tag, text.codeUnits)).readTime();

void main() {
  group('INTEGER', () {
    test('a huge one takes linear time', () {
      final bytes = _tlv(Asn1Tag.integer, List.filled(256 * 1024, 0x5A));
      final watch = Stopwatch()..start();
      expect(Asn1Reader(bytes).readInteger().bitLength, 256 * 1024 * 8 - 1);
      expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
    });

    test('negative values keep their sign', () {
      final reader = Asn1Reader(_tlv(Asn1Tag.integer, [0xFF, 0x00]));
      expect(reader.readInteger(), BigInt.from(-256));
    });
  });

  group('OID', () {
    test('the second arc can pass 39 under 2', () {
      expect(_oid([0x88, 0x37]), '2.999');
      expect(_oid([0x55, 0x04, 0x03]), '2.5.4.3');
      expect(_oid([0x2A, 0x86, 0x48]), '1.2.840');
    });

    test('arcs of 128 bits are exact', () {
      final arc = [0x83, ...List.filled(17, 0xFF), 0x7F];
      final largest = (BigInt.one << 128) - BigInt.one;
      expect(_oid([0x69, ...arc]), '2.25.$largest');
    });

    test('one that is cut short or absurdly long is refused', () {
      expect(() => _oid([0x55, 0x84]), throwsFormatException);
      expect(
        () => _oid([0x55, ...List.filled(100, 0xFF), 0x01]),
        throwsFormatException,
      );
    });
  });

  group('time', () {
    test('a zone is applied', () {
      expect(
        _time(Asn1Tag.utcTime, '260101003000+0100'),
        DateTime.utc(2025, 12, 31, 23, 30),
      );
      expect(
        _time(Asn1Tag.generalizedTime, '20260101003000-0230'),
        DateTime.utc(2026, 1, 1, 3),
      );
    });

    test('seconds are optional in UTCTime', () {
      expect(
        _time(Asn1Tag.utcTime, '2601010030Z'),
        DateTime.utc(2026, 1, 1, 0, 30),
      );
    });

    test('what is no date is refused', () {
      for (final text in [
        '261301000000Z',
        '260231000000Z',
        '260101250000Z',
        'x',
      ]) {
        expect(() => _time(Asn1Tag.utcTime, text), throwsFormatException);
      }
    });
  });

  group('strings', () {
    String read(int tag, List<int> bytes) =>
        Asn1Reader(_tlv(tag, bytes)).readString();

    test('Latin-1 in an old type is read as Latin-1', () {
      expect(read(Asn1Tag.t61String, [0x4D, 0x55, 0xD1, 0x4F, 0x5A]), 'MUÑOZ');
    });

    test('UTF-8 in an old type is read as UTF-8', () {
      expect(
        read(Asn1Tag.t61String, [0x4D, 0x55, 0xC3, 0x91, 0x4F, 0x5A]),
        'MUÑOZ',
      );
    });

    test('BMPString is UTF-16', () {
      expect(read(Asn1Tag.bmpString, [0x00, 0x4D, 0x00, 0xD1]), 'MÑ');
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
