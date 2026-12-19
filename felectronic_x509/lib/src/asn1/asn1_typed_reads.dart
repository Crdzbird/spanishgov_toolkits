part of 'asn1_reader.dart';

/// Reads each ASN.1 type by name, throwing [FormatException] when the next
/// object is of another.
mixin Asn1TypedReads {
  Uint8List get _bytes;

  /// Whether there are more bytes to read within the current scope.
  bool get hasMore;

  /// Current read position.
  int get offset;

  /// Read the next ASN.1 object (tag + length + value).
  Asn1Object readObject();

  /// Peek at the next tag without advancing the offset.
  int peekTag();

  /// Read a SEQUENCE and return a reader scoped to its contents.
  Asn1Reader readSequence() => _enter(_read(Asn1Tag.sequence, 'SEQUENCE'));

  /// Read a SET and return a reader scoped to its contents.
  Asn1Reader readSet() => _enter(_read(Asn1Tag.set_, 'SET'));

  /// Read an INTEGER as [BigInt].
  BigInt readInteger() => decodeAsn1Integer(readIntegerBytes());

  /// Read an INTEGER as its two's complement bytes, most significant first.
  Uint8List readIntegerBytes() => _read(Asn1Tag.integer, 'INTEGER');

  /// Read an OBJECT IDENTIFIER as a dot-separated string (e.g. `"2.5.4.3"`).
  String readOid() => decodeAsn1Oid(_read(Asn1Tag.oid, 'OID'));

  /// Read a BIT STRING and return the content bytes (without the
  /// unused-bits prefix byte).
  Uint8List readBitString() {
    final raw = readBitStringRaw();
    if (raw.isEmpty) throw const FormatException('BIT STRING is empty');
    return Uint8List.sublistView(raw, 1);
  }

  /// Read a BIT STRING including the unused-bits byte.
  Uint8List readBitStringRaw() => _read(Asn1Tag.bitString, 'BIT STRING');

  /// Read an OCTET STRING.
  Uint8List readOctetString() => _read(Asn1Tag.octetString, 'OCTET STRING');

  /// Read a string of any type.
  String readString() => decodeAsn1String(readObject());

  /// Read a UTCTime or GeneralizedTime as a UTC [DateTime].
  DateTime readTime() => decodeAsn1Time(readObject());

  /// Skip a context-tagged `[n]` element if it is the next element, whether
  /// it is constructed or primitive.
  ///
  /// Returns `true` if it was present and skipped.
  bool skipContextTag(int n) {
    if (!hasMore || peekTag() & ~_constructed != _context | n) return false;
    readObject();
    return true;
  }

  /// Read a context-tagged `[n]` and return a reader over its contents,
  /// or `null` if the next element is not that tag.
  Asn1Reader? readContextTag(int n) {
    if (!hasMore || peekTag() != _context | _constructed | n) return null;
    return _enter(readObject().bytes);
  }

  static const _context = 0x80;
  static const _constructed = 0x20;

  /// A reader over [contents], the value just read.
  Asn1Reader _enter(Uint8List contents) =>
      Asn1Reader._(_bytes, offset - contents.length, offset);

  Uint8List _read(int tag, String name) {
    final Asn1Object(tag: actual, :bytes) = readObject();
    if (actual == tag) return bytes;
    throw FormatException(
      'Expected $name (0x${tag.toRadixString(16).padLeft(2, '0')}), '
      'got 0x${actual.toRadixString(16)}',
    );
  }
}
