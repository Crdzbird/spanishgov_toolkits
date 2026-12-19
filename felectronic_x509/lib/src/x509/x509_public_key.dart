import 'dart:typed_data';

import 'package:felectronic_x509/src/asn1/asn1_integer.dart';
import 'package:felectronic_x509/src/asn1/asn1_reader.dart';
import 'package:felectronic_x509/src/asn1/asn1_tag.dart';

/// Well-known public key algorithm OIDs.
const _pkAlgorithmOids = <String, String>{
  '1.2.840.113549.1.1.1': 'RSA',
  '1.2.840.10045.2.1': 'EC',
};

/// Bit sizes of the P-256, P-384 and P-521 curves.
const _ecCurves = <String, int>{
  '1.2.840.10045.3.1.7': 256,
  '1.3.132.0.34': 384,
  '1.3.132.0.35': 521,
};

/// Utility for extracting public key metadata from SubjectPublicKeyInfo.
abstract final class X509PublicKeyUtil {
  /// Return the algorithm name for a public key algorithm OID.
  static String algorithmName(String oid) => _pkAlgorithmOids[oid] ?? oid;

  /// Reads a SubjectPublicKeyInfo.
  static ({String algorithm, int size, Uint8List bytes}) read(Asn1Reader info) {
    final algorithm = info.readSequence();
    final oid = algorithm.readOid();
    final hasCurve = algorithm.hasMore && algorithm.peekTag() == Asn1Tag.oid;
    final curve = hasCurve ? algorithm.readOid() : null;
    final bytes = info.readBitString();
    return (
      algorithm: algorithmName(oid),
      size: keySize(algorithmOid: oid, keyBytes: bytes, parameterOid: curve),
      bytes: bytes,
    );
  }

  /// Compute the key size in bits from the algorithm OID, optional parameter
  /// OID, and the raw key bytes.
  static int keySize({
    required String algorithmOid,
    required Uint8List keyBytes,
    String? parameterOid,
  }) {
    final name = _pkAlgorithmOids[algorithmOid];
    if (name == 'RSA') {
      return _rsaKeySize(keyBytes);
    }
    if (name == 'EC' && parameterOid != null) {
      return _ecCurves[parameterOid] ?? (keyBytes.length * 4);
    }
    return keyBytes.length * 8;
  }

  /// The length of the modulus, the first INTEGER in the key.
  static int _rsaKeySize(Uint8List keyBytes) {
    try {
      final key = Asn1Reader(keyBytes).readSequence();
      return asn1IntegerBitLength(key.readIntegerBytes());
    } on FormatException {
      return keyBytes.length * 8;
    }
  }
}
