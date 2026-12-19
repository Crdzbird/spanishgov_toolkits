import 'package:felectronic_x509/felectronic_x509.dart';
import 'package:test/test.dart';

import 'helpers/asn1_builders.dart';

void main() {
  group('time', () {
    test('a zone is applied', () {
      expect(
        decodeTime(Asn1Tag.utcTime, '260101003000+0100'),
        DateTime.utc(2025, 12, 31, 23, 30),
      );
      expect(
        decodeTime(Asn1Tag.generalizedTime, '20260101003000-0230'),
        DateTime.utc(2026, 1, 1, 3),
      );
    });

    test('seconds are optional in UTCTime', () {
      expect(
        decodeTime(Asn1Tag.utcTime, '2601010030Z'),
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
        expect(() => decodeTime(Asn1Tag.utcTime, text), throwsFormatException);
      }
    });
  });

  group('strings', () {
    String read(int tag, List<int> bytes) =>
        Asn1Reader(tlv(tag, bytes)).readString();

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
}
