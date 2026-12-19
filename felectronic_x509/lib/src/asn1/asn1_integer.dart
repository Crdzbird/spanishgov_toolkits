import 'dart:typed_data';

import 'package:felectronic_x509/src/hex.dart';

/// The value of an INTEGER from its two's complement [bytes].
///
/// Takes time in proportion to the length, through hexadecimal: adding one
/// byte at a time is quadratic, and a certificate can claim any length.
BigInt decodeAsn1Integer(Uint8List bytes) {
  if (bytes.isEmpty) return BigInt.zero;
  final magnitude = BigInt.parse(hexOf(bytes), radix: 16);
  final isNegative = bytes[0] & 0x80 != 0;
  return isNegative
      ? magnitude - (BigInt.one << (bytes.length * 8))
      : magnitude;
}

/// How many bits the positive INTEGER in [bytes] needs.
int asn1IntegerBitLength(Uint8List bytes) {
  final first = bytes.indexWhere((byte) => byte != 0);
  if (first < 0) return 0;
  return (bytes.length - first - 1) * 8 + bytes[first].bitLength;
}
