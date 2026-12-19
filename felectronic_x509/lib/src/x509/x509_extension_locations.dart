import 'dart:convert';

import 'package:felectronic_x509/src/asn1/asn1_object.dart';
import 'package:felectronic_x509/src/asn1/asn1_reader.dart';
import 'package:felectronic_x509/src/x509/x509_extension_reader.dart';

/// The names and addresses in a certificate's extensions.
///
/// One that is missing or malformed reads as empty.
mixin X509ExtensionLocations implements X509ExtensionReader {
  /// Subject Alternative Names (DNS names, emails, URIs).
  List<String> get subjectAltNames => readExtension(
        '2.5.29.17',
        const [],
        (value) => _names(value.readSequence(), const {_email, _dns, _uri}),
      );

  /// CRL Distribution Point URLs.
  List<String> get crlDistributionPoints =>
      readExtension('2.5.29.31', const [], (value) {
        final points = value.readSequence();
        return readAll(points, () {
          final point = points.readSequence().readContextTag(0);
          final fullName = point?.readContextTag(0);
          if (fullName == null) return const <String>[];
          return _names(fullName, const {_uri});
        }).expand((urls) => urls).toList();
      });

  /// OCSP responder URLs (from Authority Information Access).
  List<String> get ocspUrls => _accessUrls('1.3.6.1.5.5.7.48.1');

  /// CA Issuer URLs (from Authority Information Access).
  List<String> get caIssuerUrls => _accessUrls('1.3.6.1.5.5.7.48.2');

  List<String> _accessUrls(String method) =>
      readExtension('1.3.6.1.5.5.7.1.1', const [], (value) {
        final descriptions = value.readSequence();
        return readAll(descriptions, () {
          final description = descriptions.readSequence();
          if (description.readOid() != method) return const <String>[];
          return _names(description, const {_uri});
        }).expand((urls) => urls).toList();
      });
}

/// The kinds of GeneralName that are text.
const _email = 1;
const _dns = 2;
const _uri = 6;

List<String> _names(Asn1Reader names, Set<int> kinds) => [
      for (final name in readAll(names, names.readObject))
        if (name.isContextTag && kinds.contains(name.contextTagNumber))
          _text(name),
    ];

String _text(Asn1Object name) => utf8.decode(name.bytes, allowMalformed: true);
