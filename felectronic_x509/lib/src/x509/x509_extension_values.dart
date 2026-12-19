import 'dart:typed_data';

import 'package:felectronic_x509/src/asn1/asn1_object.dart';
import 'package:felectronic_x509/src/asn1/asn1_tag.dart';
import 'package:felectronic_x509/src/hex.dart';
import 'package:felectronic_x509/src/x509/x509_extension_reader.dart';
import 'package:felectronic_x509/src/x509/x509_oid_names.dart';

/// What a certificate's extensions say.
///
/// One that is missing or malformed reads as empty, since a certificate can be
/// useful without it.
mixin X509ExtensionValues implements X509ExtensionReader {
  /// Key Usage flags (e.g. `["digitalSignature", "nonRepudiation"]`).
  List<String> get keyUsage => readExtension('2.5.29.15', const [], (value) {
        final raw = value.readBitStringRaw();
        final bits = raw.length < 2 ? 0 : (raw.length - 1) * 8 - raw[0];
        return [
          for (var i = 0; i < bits && i < keyUsageNames.length; i++)
            if (raw[1 + i ~/ 8] & (0x80 >> i % 8) != 0) keyUsageNames[i],
        ];
      });

  /// Extended Key Usage OIDs (with human-readable names where known).
  List<String> get extendedKeyUsage =>
      readExtension('2.5.29.37', const [], (value) {
        final usages = value.readSequence();
        return readAll(usages, () {
          final oid = usages.readOid();
          return extendedKeyUsageNames[oid] ?? oid;
        });
      });

  /// Whether this certificate is a Certificate Authority (from Basic
  /// Constraints).
  bool get isCA => readExtension('2.5.29.19', false, (value) {
        final constraints = value.readSequence();
        if (!constraints.hasMore) return false;
        final Asn1Object(:tag, :bytes) = constraints.readObject();
        return tag == Asn1Tag.boolean && bytes.isNotEmpty && bytes[0] != 0;
      });

  /// Certificate Policy OIDs.
  List<String> get certificatePolicies =>
      readExtension('2.5.29.32', const [], (value) {
        final policies = value.readSequence();
        return readAll(policies, () => policies.readSequence().readOid());
      });

  /// Authority Key Identifier as a hex string, or `null` if absent.
  String? get authorityKeyIdentifier =>
      readExtension('2.5.29.35', null, (value) {
        final id = value.readSequence().readObject();
        final isKeyId = id.isContextTag && id.contextTagNumber == 0;
        return isKeyId ? _colonHex(id.bytes) : null;
      });

  /// Subject Key Identifier as a hex string, or `null` if absent.
  String? get subjectKeyIdentifier => readExtension(
        '2.5.29.14',
        null,
        (value) => _colonHex(value.readOctetString()),
      );
}

String _colonHex(Uint8List bytes) => hexOf(bytes, separator: ':');
