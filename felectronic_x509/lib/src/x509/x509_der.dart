import 'dart:typed_data';

import 'package:felectronic_x509/src/asn1/asn1_reader.dart';
import 'package:felectronic_x509/src/asn1/asn1_tag.dart';
import 'package:felectronic_x509/src/hex.dart';
import 'package:felectronic_x509/src/x509/x509_certificate.dart';
import 'package:felectronic_x509/src/x509/x509_extension.dart';
import 'package:felectronic_x509/src/x509/x509_extension_reader.dart';
import 'package:felectronic_x509/src/x509/x509_name.dart';
import 'package:felectronic_x509/src/x509/x509_public_key.dart';

/// Parses [der], in the order RFC 5280 gives a Certificate its fields.
X509Certificate parseX509Certificate(Uint8List der) {
  final certificate = Asn1Reader(der).readSequence();
  final tbsStart = certificate.offset;
  final tbs = certificate.readSequence();
  final tbsEnd = certificate.offset;

  final version = tbs.readContextTag(0)?.readInteger().toInt() ?? 0;
  final serialNumber = _serialNumber(tbs.readIntegerBytes());
  final signatureAlgorithm = tbs.readSequence().readOid();
  final issuer = _name(tbs.readSequence());
  final validity = tbs.readSequence();
  final notValidBefore = validity.readTime();
  final notValidAfter = validity.readTime();
  final subject = _name(tbs.readSequence());
  final key = X509PublicKeyUtil.read(tbs.readSequence());
  final extensions = _extensions(tbs);

  certificate.skip();
  return X509Certificate(
    version: version + 1,
    serialNumber: serialNumber,
    signatureAlgorithm: signatureAlgorithm,
    issuer: issuer,
    subject: subject,
    notValidBefore: notValidBefore,
    notValidAfter: notValidAfter,
    publicKeyAlgorithm: key.algorithm,
    publicKeySize: key.size,
    publicKeyBytes: key.bytes,
    extensions: extensions,
    signatureBytes: certificate.readBitString(),
    tbsCertificateBytes: Uint8List.sublistView(der, tbsStart, tbsEnd),
    derEncoded: der,
  );
}

/// The serial as hexadecimal, without leading zeros.
String _serialNumber(Uint8List bytes) {
  final digits = hexOf(bytes);
  final first = digits.indexOf(RegExp('[^0]'));
  return first < 0 ? '0' : digits.substring(first);
}

X509Name _name(Asn1Reader name) {
  final attributes = <MapEntry<String, String>>[];
  while (name.hasMore) {
    final relative = name.readSet();
    while (relative.hasMore) {
      final attribute = relative.readSequence();
      attributes.add(MapEntry(attribute.readOid(), attribute.readString()));
    }
  }
  return X509Name.fromEntries(attributes);
}

/// Reads the extensions, after the two unique identifiers old certificates
/// can have before them.
List<X509Extension> _extensions(Asn1Reader tbs) {
  tbs
    ..skipContextTag(1)
    ..skipContextTag(2);
  final extensions = tbs.readContextTag(3)?.readSequence();
  if (extensions == null) return const [];
  return readAll(extensions, () => _extension(extensions.readSequence()));
}

X509Extension _extension(Asn1Reader extension) {
  final oid = extension.readOid();
  var isCritical = false;
  if (extension.hasMore && extension.peekTag() == Asn1Tag.boolean) {
    isCritical = extension.readObject().bytes.any((byte) => byte != 0);
  }
  return X509Extension(
    oid: oid,
    isCritical: isCritical,
    value: extension.readOctetString(),
  );
}
