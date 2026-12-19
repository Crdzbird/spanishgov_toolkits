import 'dart:typed_data';

import 'package:felectronic_x509/felectronic_x509.dart';

/// A DER object of [tag] holding [parts].
Uint8List der(int tag, List<List<int>> parts) {
  final value = parts.expand((part) => part).toList();
  final size = value.length;
  return Uint8List.fromList([
    tag,
    if (size > 127) ...[0x82, size >> 8],
    size & 0xFF,
    ...value,
  ]);
}

/// The attribute `2.5.4.[arc]` with a UTF-8 [value].
Uint8List attribute(int arc, String value) => der(0x31, [
      der(0x30, [
        der(Asn1Tag.oid, [
          [0x55, 0x04, arc],
        ]),
        der(Asn1Tag.utf8String, [value.codeUnits]),
      ]),
    ]);

/// A small certificate, with [beforeExtensions] just ahead of a key usage of
/// digitalSignature. Its key and signature are made up.
Uint8List certificate({
  List<Uint8List> subject = const [],
  List<Uint8List> beforeExtensions = const [],
}) {
  final rsa = der(0x30, [
    der(Asn1Tag.oid, [
      [0x2A, 0x86, 0x48, 0x86, 0xF7, 0x0D, 0x01, 0x01, 0x01],
    ]),
  ]);
  final time = der(Asn1Tag.utcTime, ['260101000000Z'.codeUnits]);
  final keyUsage = der(0x30, [
    der(Asn1Tag.oid, [
      [0x55, 0x1D, 0x0F],
    ]),
    der(Asn1Tag.octetString, [
      [0x03, 0x02, 0x07, 0x80],
    ]),
  ]);
  return der(0x30, [
    der(0x30, [
      der(0xA0, [
        [0x02, 1, 2],
      ]),
      [0x02, 1, 7],
      rsa,
      der(0x30, subject),
      der(0x30, [time, time]),
      der(0x30, subject),
      der(0x30, [
        rsa,
        [0x03, 2, 0, 1],
      ]),
      ...beforeExtensions,
      der(0xA3, [
        der(0x30, [keyUsage]),
      ]),
    ]),
    rsa,
    [0x03, 2, 0, 1],
  ]);
}
