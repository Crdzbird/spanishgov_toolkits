import 'dart:convert';
import 'dart:typed_data';

import 'package:felectronic_x509/src/asn1/asn1_object.dart';
import 'package:felectronic_x509/src/asn1/asn1_tag.dart';

/// Decodes a UTCTime or a GeneralizedTime, as UTC.
///
/// Throws [FormatException] if [object] is neither, or is no real moment, such
/// as one in month 13.
DateTime decodeAsn1Time(Asn1Object object) => switch (object.tag) {
      Asn1Tag.utcTime => _TimeText(object.bytes).read(yearDigits: 2),
      Asn1Tag.generalizedTime => _TimeText(object.bytes).read(yearDigits: 4),
      _ => throw FormatException(
          'Expected UTCTime or GeneralizedTime, '
          'got 0x${object.tag.toRadixString(16)}',
        ),
    };

/// Reads a time digit by digit, which takes a fraction of what a regular
/// expression does.
final class _TimeText {
  _TimeText(this._text);

  final Uint8List _text;
  int _next = 0;

  DateTime read({required int yearDigits}) {
    final year = _number(yearDigits);
    final month = _number(2);
    final day = _number(2);
    final hour = _number(2);
    final minute = _number(2);
    final second = yearDigits == 4 || _isDigit ? _number(2) : 0;
    if (yearDigits == 4) _skipFraction();
    final time = DateTime.utc(
      yearDigits == 2 ? _century(year) : year,
      month,
      day,
      hour,
      minute,
      second,
    );
    final exists = time.month == month &&
        time.day == day &&
        time.hour == hour &&
        time.minute == minute;
    final offset = _offset();
    if (!exists || _next != _text.length) throw _invalid;
    return time.subtract(offset);
  }

  bool get _isDigit => _next < _text.length && (_text[_next] ^ _zero) < 10;

  int _number(int digits) {
    var number = 0;
    for (var i = 0; i < digits; i++) {
      if (!_isDigit) throw _invalid;
      number = number * 10 + _text[_next++] - _zero;
    }
    return number;
  }

  void _skipFraction() {
    final isFraction =
        _next < _text.length && '.,'.codeUnits.contains(_text[_next]);
    if (!isFraction) return;
    _next++;
    _number(1);
    while (_isDigit) {
      _next++;
    }
  }

  /// The zone, which is UTC if it is `Z` or missing.
  Duration _offset() {
    if (_next == _text.length) return Duration.zero;
    final sign = switch (_text[_next++]) {
      0x5A => 0,
      0x2B => 1,
      0x2D => -1,
      _ => throw _invalid,
    };
    if (sign == 0) return Duration.zero;
    return Duration(hours: _number(2), minutes: _number(2)) * sign;
  }

  FormatException get _invalid =>
      FormatException('Invalid time: ${latin1.decode(_text)}');
}

const _zero = 0x30;

/// A two-digit year, which X.509 places between 1950 and 2049.
int _century(int year) => year >= 50 ? 1900 + year : 2000 + year;
