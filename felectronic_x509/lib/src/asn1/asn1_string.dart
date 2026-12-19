import 'dart:convert';
import 'dart:typed_data';

import 'package:felectronic_x509/src/asn1/asn1_object.dart';
import 'package:felectronic_x509/src/asn1/asn1_tag.dart';

/// Decodes a string of any ASN.1 type. Never throws.
///
/// Only a UTF8String promises its encoding. The older types are often UTF-8
/// as well, and Latin-1 when they are not, as in `MU\u{D1}OZ` on certificates
/// from before UTF8String was common.
String decodeAsn1String(Asn1Object object) => switch (object.tag) {
      Asn1Tag.bmpString => _decodeBmp(object.bytes),
      Asn1Tag.utf8String => utf8.decode(object.bytes, allowMalformed: true),
      _ => _decodeLegacy(object.bytes),
    };

String _decodeLegacy(Uint8List bytes) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return latin1.decode(bytes);
  }
}

String _decodeBmp(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  return String.fromCharCodes([
    for (var i = 0; i + 1 < bytes.length; i += 2) data.getUint16(i),
  ]);
}
