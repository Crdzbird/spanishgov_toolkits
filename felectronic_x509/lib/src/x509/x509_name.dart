import 'package:felectronic_x509/src/x509/x509_oid_names.dart';

/// An X.509 Distinguished Name comprised of attribute OID-value pairs.
///
/// Provides convenience getters for common attributes (CN, O, C, etc.) as well
/// as the raw [attributes] map keyed by OID.
class X509Name {
  /// Creates an [X509Name] from a map of OID strings to their values.
  const X509Name(this.attributes) : _entries = null;

  /// Creates an [X509Name] from its attributes in order, where an OID can
  /// appear more than once.
  X509Name.fromEntries(List<MapEntry<String, String>> entries)
      : attributes = Map.unmodifiable(Map.fromEntries(entries)),
        _entries = List.unmodifiable(entries);

  /// Raw RDN attributes as OID -> value pairs.
  ///
  /// Holds the last value of an attribute that is repeated; see [values].
  final Map<String, String> attributes;

  final List<MapEntry<String, String>>? _entries;

  /// Every attribute, in the order of the certificate.
  Iterable<MapEntry<String, String>> get entries =>
      _entries ?? attributes.entries;

  /// Every value of the attribute [oid], such as all the organizational units.
  List<String> values(String oid) => [
        for (final entry in entries)
          if (entry.key == oid) entry.value,
      ];

  /// Common Name (CN) -- OID 2.5.4.3.
  String get commonName => attributes['2.5.4.3'] ?? '';

  /// Organization (O) -- OID 2.5.4.10.
  String get organization => attributes['2.5.4.10'] ?? '';

  /// Organizational Unit (OU) -- OID 2.5.4.11.
  String get organizationalUnit => attributes['2.5.4.11'] ?? '';

  /// Country (C) -- OID 2.5.4.6.
  String get country => attributes['2.5.4.6'] ?? '';

  /// State or Province (ST) -- OID 2.5.4.8.
  String get state => attributes['2.5.4.8'] ?? '';

  /// Locality (L) -- OID 2.5.4.7.
  String get locality => attributes['2.5.4.7'] ?? '';

  /// Serial Number -- OID 2.5.4.5 (e.g. NIF for Spanish DNIe).
  String get serialNumber => attributes['2.5.4.5'] ?? '';

  /// Email -- OID 1.2.840.113549.1.9.1.
  String get email => attributes['1.2.840.113549.1.9.1'] ?? '';

  /// Full distinguished name string (e.g. `"CN=..., O=..., C=..."`).
  String get distinguishedName => entries
      .map((e) => '${nameAttributeNames[e.key] ?? e.key}=${e.value}')
      .join(', ');

  Iterable<(String, String)> get _pairs => entries.map((e) => (e.key, e.value));

  @override
  bool operator ==(Object other) {
    if (other is! X509Name) return false;
    final pairs = _pairs.toSet();
    return entries.length == other.entries.length &&
        other._pairs.every(pairs.contains);
  }

  @override
  int get hashCode => Object.hashAllUnordered(_pairs);

  @override
  String toString() => distinguishedName;
}
