import 'dart:typed_data';

import 'package:felectronic_x509/src/x509/x509_extension.dart';
import 'package:felectronic_x509/src/x509/x509_extension_locations.dart';
import 'package:felectronic_x509/src/x509/x509_extension_reader.dart';
import 'package:felectronic_x509/src/x509/x509_extension_values.dart';
import 'package:felectronic_x509/src/x509/x509_name.dart';
import 'package:felectronic_x509/src/x509/x509_oid_names.dart';
import 'package:felectronic_x509/src/x509/x509_pem.dart';

/// A parsed X.509 certificate, from `X509Parser`.
class X509Certificate
    with X509ExtensionReader, X509ExtensionValues, X509ExtensionLocations {
  /// Creates a certificate.
  const X509Certificate({
    required this.version,
    required this.serialNumber,
    required this.signatureAlgorithm,
    required this.issuer,
    required this.subject,
    required this.notValidBefore,
    required this.notValidAfter,
    required this.publicKeyAlgorithm,
    required this.publicKeySize,
    required this.publicKeyBytes,
    required this.extensions,
    required this.signatureBytes,
    required this.tbsCertificateBytes,
    required this.derEncoded,
  });

  /// Certificate version (1, 2, or 3).
  final int version;

  /// Serial number as a hex string.
  final String serialNumber;

  /// Signature algorithm OID (e.g. `"1.2.840.113549.1.1.11"`).
  final String signatureAlgorithm;

  /// Issuer distinguished name.
  final X509Name issuer;

  /// Subject distinguished name.
  final X509Name subject;

  /// Validity start, in UTC.
  final DateTime notValidBefore;

  /// Validity end, in UTC.
  final DateTime notValidAfter;

  /// Public key algorithm name (e.g. `"RSA"`, `"EC"`).
  final String publicKeyAlgorithm;

  /// Public key size in bits.
  final int publicKeySize;

  /// Raw public key bytes.
  final Uint8List publicKeyBytes;

  @override
  final List<X509Extension> extensions;

  /// Signature bytes.
  final Uint8List signatureBytes;

  /// The part of the certificate that is signed.
  final Uint8List tbsCertificateBytes;

  /// The whole certificate as DER.
  final Uint8List derEncoded;

  /// Signature algorithm name (e.g. `"SHA256withRSA"`).
  String get signatureAlgorithmName =>
      signatureAlgorithmNames[signatureAlgorithm] ?? signatureAlgorithm;

  /// Whether the certificate is currently within its validity period.
  bool get isCurrentlyValid =>
      !isExpired && DateTime.now().isAfter(notValidBefore);

  /// Whether the certificate has expired.
  bool get isExpired => DateTime.now().isAfter(notValidAfter);

  /// Whether the issuer is the subject.
  bool get isSelfSigned => issuer == subject;

  /// Days remaining until the certificate expires (negative if expired).
  int get daysUntilExpiry => notValidAfter.difference(DateTime.now()).inDays;

  /// PEM-encoded certificate string.
  String get pem => encodePem(derEncoded);

  @override
  String toString() => 'X509Certificate(subject=${subject.distinguishedName}, '
      'issuer=${issuer.distinguishedName}, '
      'serial=$serialNumber, '
      'valid=$notValidBefore..$notValidAfter)';
}
