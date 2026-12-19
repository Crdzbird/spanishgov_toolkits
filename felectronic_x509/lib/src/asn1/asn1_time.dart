import 'dart:convert';

import 'package:felectronic_x509/src/asn1/asn1_object.dart';
import 'package:felectronic_x509/src/asn1/asn1_tag.dart';

final _utcTime = RegExp(
  r'^(\d{2})(\d{2})(\d{2})(\d{2})(\d{2})(\d{2})?(?:Z|([+-])(\d{2})(\d{2}))?$',
);
final _generalizedTime = RegExp(
  r'^(\d{4})(\d{2})(\d{2})(\d{2})(\d{2})(\d{2})(?:[.,]\d+)?'
  r'(?:Z|([+-])(\d{2})(\d{2}))?$',
);

/// Decodes a UTCTime or a GeneralizedTime, as UTC.
///
/// Throws [FormatException] if [object] is neither, or is no real moment, such
/// as one in month 13.
DateTime decodeAsn1Time(Asn1Object object) {
  final text = latin1.decode(object.bytes);
  final match = switch (object.tag) {
    Asn1Tag.utcTime => _utcTime.firstMatch(text),
    Asn1Tag.generalizedTime => _generalizedTime.firstMatch(text),
    _ => throw FormatException(
        'Expected UTCTime or GeneralizedTime, '
        'got 0x${object.tag.toRadixString(16)}',
      ),
  };
  if (match == null) throw FormatException('Invalid time: $text');
  int field(int group) => int.parse(match.group(group) ?? '0');

  final year = object.tag == Asn1Tag.utcTime ? _century(field(1)) : field(1);
  final local = DateTime.utc(
    year,
    field(2),
    field(3),
    field(4),
    field(5),
    field(6),
  );
  final normalized = (local.month, local.day, local.hour, local.minute);
  if (normalized != (field(2), field(3), field(4), field(5))) {
    throw FormatException('Invalid time: $text');
  }
  final offset = Duration(hours: field(8), minutes: field(9));
  return match.group(7) == '-' ? local.add(offset) : local.subtract(offset);
}

/// A two-digit year, which X.509 places between 1950 and 2049.
int _century(int year) => year >= 50 ? 1900 + year : 2000 + year;
