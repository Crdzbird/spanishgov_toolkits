import 'dart:typed_data';

import 'package:felectronic_x509/src/asn1/asn1_integer.dart';
import 'package:felectronic_x509/src/asn1/asn1_object.dart';
import 'package:felectronic_x509/src/asn1/asn1_oid.dart';
import 'package:felectronic_x509/src/asn1/asn1_string.dart';
import 'package:felectronic_x509/src/asn1/asn1_tag.dart';
import 'package:felectronic_x509/src/asn1/asn1_time.dart';

part 'asn1_typed_reads.dart';

/// Low-level ASN.1 DER reader that walks a byte buffer extracting TLV
/// (Tag-Length-Value) structures.
///
/// Values are views into the buffer, not copies, and [offset] counts from the
/// start of it in every nested reader too.
class Asn1Reader with Asn1TypedReads {
  /// Creates a reader over the given byte buffer starting at the given
  /// position.
  Asn1Reader(this._bytes, [this._offset = 0]) : _end = _bytes.length;

  Asn1Reader._(this._bytes, this._offset, this._end);

  @override
  final Uint8List _bytes;
  int _offset;
  final int _end;

  @override
  bool get hasMore => _offset < _end;

  @override
  int get offset => _offset;

  @override
  Asn1Object readObject() {
    _ensureAvailable(2, 'reading ASN.1 object');
    final start = _offset;
    final tag = _bytes[_offset++];
    final length = _readLength();
    final headerLength = _offset - start;
    _ensureAvailable(length, 'reading an ASN.1 value');
    final value = Uint8List.sublistView(_bytes, _offset, _offset + length);
    _offset += length;
    return Asn1Object(tag: tag, bytes: value, headerLength: headerLength);
  }

  @override
  int peekTag() {
    _ensureAvailable(1, 'peeking at ASN.1 tag');
    return _bytes[_offset];
  }

  /// Skip the current ASN.1 object.
  void skip() => readObject();

  /// Read all remaining bytes in the current scope.
  Uint8List readRemaining() {
    final result = Uint8List.sublistView(_bytes, _offset, _end);
    _offset = _end;
    return result;
  }

  /// Decode an OID from its DER-encoded value bytes.
  static String decodeOid(Uint8List bytes) => decodeAsn1Oid(bytes);

  int _readLength() {
    final first = _bytes[_offset++];
    if (first < 0x80) return first;
    if (first == 0x80) {
      throw const FormatException(
        'Indefinite-length encoding is not supported in DER',
      );
    }
    final count = first & 0x7F;
    if (count > 4) {
      throw FormatException('ASN.1 length too large: $count bytes');
    }
    _ensureAvailable(count, 'reading ASN.1 multi-byte length');
    var length = 0;
    for (var i = 0; i < count; i++) {
      length = length * 256 + _bytes[_offset++];
    }
    return length;
  }

  void _ensureAvailable(int needed, String context) {
    if (_offset + needed <= _end) return;
    throw FormatException(
      'Unexpected end of data while $context '
      '(need $needed bytes at offset $_offset, '
      'but only ${_end - _offset} remain)',
    );
  }
}
