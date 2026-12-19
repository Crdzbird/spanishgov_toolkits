import 'dart:typed_data';

import 'package:felectronic_certificates_platform_interface/src/generated/messages.g.dart';
import 'package:felectronic_certificates_platform_interface/src/models/cert_key_usage.dart';
import 'package:felectronic_x509/felectronic_x509.dart';
import 'package:flutter/foundation.dart' show immutable;

/// {@template device_certificate}
/// Represents a certificate stored on the device (keychain / keystore).
/// {@endtemplate}
@immutable
class DeviceCertificate {
  /// {@macro device_certificate}
  const DeviceCertificate({
    required this.serialNumber,
    required this.holderName,
    required this.issuerName,
    required this.expirationDate,
    required this.usages,
    required this.encoded,
    this.alias,
    this.chain = const [],
  });

  /// Builds a certificate from a platform message.
  ///
  /// A certificate that cannot be decoded has empty names, no usages and a
  /// `null` [expirationDate], so that it does not fail a whole listing.
  factory DeviceCertificate.fromMessage(DeviceCertificateMessage message) {
    final parsed = _parse(message.encoded);
    return DeviceCertificate(
      serialNumber: message.serialNumber,
      alias: message.alias,
      holderName: parsed?.subject.commonName ?? '',
      issuerName: parsed?.issuer.commonName ?? '',
      expirationDate: parsed?.notValidAfter,
      usages: parsed == null
          ? const []
          : CertKeyUsage.fromX509Flags(parsed.keyUsage),
      encoded: message.encoded,
      chain: message.chain ?? const [],
    );
  }

  static X509Certificate? _parse(Uint8List der) {
    try {
      return X509Parser.fromDer(der);
    } on FormatException {
      return null;
    }
  }

  /// Certificate serial number (hex string).
  final String serialNumber;

  /// Optional alias / label.
  final String? alias;

  /// Holder (subject) common name.
  final String holderName;

  /// Issuer common name.
  final String issuerName;

  /// Certificate expiration date (`notAfter`), as a UTC instant.
  ///
  /// `null` if the certificate could not be decoded.
  final DateTime? expirationDate;

  /// Key usage flags for this certificate.
  final List<CertKeyUsage> usages;

  /// DER-encoded certificate bytes.
  final Uint8List encoded;

  /// The certificate chain, leaf first, DER-encoded.
  ///
  /// Empty when the platform could not build one; see [signingChain].
  final List<Uint8List> chain;

  /// The chain to present when signing, always at least the leaf.
  ///
  /// The @firma service needs the intermediates it does not already hold.
  List<Uint8List> get signingChain => chain.isEmpty ? [encoded] : chain;

  @override
  bool operator ==(Object other) =>
      other is DeviceCertificate &&
      runtimeType == other.runtimeType &&
      serialNumber == other.serialNumber;

  @override
  int get hashCode => serialNumber.hashCode;

  @override
  String toString() =>
      'DeviceCertificate(serialNumber: $serialNumber, '
      'holder: $holderName, issuer: $issuerName, '
      'expires: $expirationDate, usages: $usages)';
}
