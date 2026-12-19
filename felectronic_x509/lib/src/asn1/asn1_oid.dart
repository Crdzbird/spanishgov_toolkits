import 'dart:typed_data';

/// Past this an arc no longer fits the 53 bits an `int` has on the web.
const _largestInt = 0x200000000000;

/// Enough for the 128-bit arcs of UUIDs, and far from what would take time.
const _longestArc = 40;

/// Decodes an OBJECT IDENTIFIER from its DER [bytes].
///
/// Throws [FormatException] if it is empty, cut short, or has an arc longer
/// than any real one.
String decodeAsn1Oid(Uint8List bytes) {
  if (bytes.isEmpty) throw const FormatException('OID value is empty');
  if (bytes.last & 0x80 != 0) throw const FormatException('OID is cut short');
  final isShort = bytes.length == 3 && bytes[0] >= 80 && _areSmall(bytes);
  if (isShort) return '2.${bytes[0] - 80}.${bytes[1]}.${bytes[2]}';
  final result = StringBuffer();
  var start = 0;
  for (var i = 0; i < bytes.length; i++) {
    if (bytes[i] & 0x80 != 0) continue;
    final arc = start == i ? bytes[i] : _arc(bytes, start, i);
    if (start == 0) _writeFirstArcs(result, arc);
    if (start > 0) {
      result
        ..write('.')
        ..write(arc);
    }
    start = i + 1;
  }
  return result.toString();
}

/// Whether each of three [bytes] is a whole arc, as in the identifiers of name
/// attributes and extensions, which are most of those in a certificate.
bool _areSmall(Uint8List bytes) => (bytes[0] | bytes[1] | bytes[2]) < 0x80;

/// The first two arcs share one number: `40 * first + second`, where the
/// first is at most 2 and only then can the second pass 39.
void _writeFirstArcs(StringBuffer result, Object arc) {
  if (arc is BigInt) {
    result.write('2.${arc - BigInt.from(80)}');
    return;
  }
  final value = arc as int;
  final first = value < 80 ? value ~/ 40 : 2;
  result
    ..write(first)
    ..write('.')
    ..write(value - first * 40);
}

/// The arc in [bytes] from [start] to [end], as an [int] or a [BigInt].
Object _arc(Uint8List bytes, int start, int end) {
  if (end - start >= _longestArc) {
    throw const FormatException('OID arc is too long');
  }
  var small = 0;
  for (var i = start; i <= end; i++) {
    if (small >= _largestInt) return _largeArc(bytes, start, end);
    small = small * 128 + (bytes[i] & 0x7F);
  }
  return small;
}

BigInt _largeArc(Uint8List bytes, int start, int end) {
  var value = BigInt.zero;
  for (var i = start; i <= end; i++) {
    value = (value << 7) | BigInt.from(bytes[i] & 0x7F);
  }
  return value;
}
