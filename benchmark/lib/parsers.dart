import 'dart:typed_data';

import 'package:asn1lib/asn1lib.dart' as asn1;
import 'package:basic_utils/basic_utils.dart' as basic;
import 'package:eid_icao/eid_icao.dart' as icao;
import 'package:felectronic_x509/felectronic_x509.dart' as felectronic;
import 'package:pkcs7/pkcs7.dart' as pkcs7;
import 'package:x509/x509.dart' as x509;
import 'package:x509_plus/x509.dart' as plus;

/// What every library is asked for: the serial number, the subject's common
/// name and when the certificate expires.
typedef Fields = ({Object? serial, String name, DateTime expiry});

const _commonName = '2.5.4.3';

/// The same task with each library, from the same input.
///
/// `basic_utils` only reads PEM, so it alone also decodes Base64, which takes
/// about 1 us here.
Map<String, Fields Function(Uint8List der, String pem)> parsers = {
  'felectronic_x509': (der, _) {
    final c = felectronic.X509Parser.fromDer(der);
    return (
      serial: c.serialNumber,
      name: c.subject.commonName,
      expiry: c.notValidAfter,
    );
  },
  'eid_icao': (der, _) {
    final c = icao.IcaoCertificate.parse(der);
    return (
      serial: c.serialNumber,
      name: c.subject.commonName ?? '',
      expiry: c.notAfter,
    );
  },
  'pkcs7': (der, _) {
    final tbs = pkcs7.X509.fromDer(der);
    final name = tbs.subject.firstWhere(
      (entry) => entry.key.objectIdentifierAsString == _commonName,
    );
    return (
      serial: tbs.serialNumber,
      name: '${name.value}',
      expiry: tbs.notAfter,
    );
  },
  'x509': (der, _) {
    final sequence = asn1.ASN1Parser(der).nextObject() as asn1.ASN1Sequence;
    final tbs = x509.X509Certificate.fromAsn1(sequence).tbsCertificate;
    return (
      serial: tbs.serialNumber,
      name: _nameIn(tbs.subject!.names),
      expiry: tbs.validity!.notAfter,
    );
  },
  'x509_plus': (der, _) {
    final sequence = asn1.ASN1Parser(der).nextObject() as asn1.ASN1Sequence;
    final tbs = plus.X509Certificate.fromAsn1(sequence).tbsCertificate;
    return (
      serial: tbs.serialNumber,
      name: _nameIn(tbs.subject!.names),
      expiry: tbs.validity!.notAfter,
    );
  },
  'basic_utils': (_, pem) {
    final tbs = basic.X509Utils.x509CertificateFromPem(pem).tbsCertificate!;
    return (
      serial: tbs.serialNumber,
      name: tbs.subject[_commonName] ?? '',
      expiry: tbs.validity.notAfter,
    );
  },
};

String _nameIn(List<Map<Object?, dynamic>> names) {
  for (final attribute in names) {
    for (final MapEntry(:key, :value) in attribute.entries) {
      if ('$key'.contains(_commonName) || '$key' == 'commonName')
        return '$value';
    }
  }
  return '';
}
