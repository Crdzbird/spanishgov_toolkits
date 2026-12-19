import 'dart:typed_data';

import 'package:felectronic_x509/felectronic_x509.dart';

Uint8List tlv(int tag, List<int> value) => Uint8List.fromList([
      tag,
      0x83,
      value.length >> 16,
      value.length >> 8 & 0xFF,
      value.length & 0xFF,
      ...value,
    ]);

String decodeOid(List<int> bytes) =>
    Asn1Reader.decodeOid(Uint8List.fromList(bytes));

DateTime decodeTime(int tag, String text) =>
    Asn1Reader(tlv(tag, text.codeUnits)).readTime();
