import 'package:felectronic_x509/felectronic_x509.dart';
import 'package:test/test.dart';

import 'helpers/hex_bytes.dart';

void main() {
  group('Asn1Reader', () {
    test('throws on truncated data', () {
      final reader = Asn1Reader(hexBytes('0205 01'));
      expect(reader.readInteger, throwsFormatException);
    });

    test('throws on indefinite-length encoding', () {
      final reader = Asn1Reader(hexBytes('3080'));
      expect(reader.readSequence, throwsFormatException);
    });

    test('throws on wrong tag when expecting SEQUENCE', () {
      final reader = Asn1Reader(hexBytes('0201 05'));
      expect(reader.readSequence, throwsFormatException);
    });
  });
}
