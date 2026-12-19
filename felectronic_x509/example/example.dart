// ignore_for_file: avoid_print, the example prints what it reads.

import 'dart:typed_data';

import 'package:felectronic_x509/felectronic_x509.dart';

void main() {
  final derBytes = Uint8List(0);

  try {
    final cert = X509Parser.fromDer(derBytes);

    print('Subject CN: ${cert.subject.commonName}');
    print('Subject O:  ${cert.subject.organization}');
    print('Subject C:  ${cert.subject.country}');

    print('Issuer CN: ${cert.issuer.commonName}');

    print('Not before: ${cert.notValidBefore}');
    print('Not after:  ${cert.notValidAfter}');

    print('Version: v${cert.version}');
    print('Serial:  ${cert.serialNumber}');
    print('Algorithm: ${cert.signatureAlgorithm}');

    print('Key algorithm: ${cert.publicKeyAlgorithm}');
    print('Key size: ${cert.publicKeySize} bits');

    for (final ext in cert.extensions) {
      print('Extension: ${ext.oid} (critical: ${ext.isCritical})');
    }
  } on FormatException catch (e) {
    print('Failed to parse certificate: $e');
  }
}
