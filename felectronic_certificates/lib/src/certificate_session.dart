import 'dart:convert';
import 'dart:typed_data';

import 'package:felectronic_certificates/src/advanced_signature.dart';
import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:felectronic_triphase/felectronic_triphase.dart';

/// {@template certificate_session}
/// A chosen device certificate, to sign with and manage.
///
/// ```dart
/// final session = await CertificateSession.select();
/// final signature = await session?.sign(data);
/// ```
/// {@endtemplate}
class CertificateSession {
  CertificateSession._(this.certificate);

  /// The selected certificate.
  final DeviceCertificate certificate;

  static FelectronicCertificatesPlatform get _platform =>
      FelectronicCertificatesPlatform.instance;

  /// A session with the certificate the user picks, or `null` if they cancel.
  static Future<CertificateSession?> select() async {
    final cert = await _platform.selectDefaultCertificate();
    return cert == null ? null : CertificateSession._(cert);
  }

  /// A session with the default certificate, or `null` if there is none.
  static Future<CertificateSession?> fromDefault() async {
    final cert = await _platform.getDefaultCertificate();
    return cert == null ? null : CertificateSession._(cert);
  }

  /// Signs [data] with this session's certificate, even if another one has
  /// become the default since.
  ///
  /// With no [format] this is a bare PKCS#1 signature, made on the device.
  /// With one it is a CAdES, PAdES or XAdES signature through the @firma
  /// service, and **[data] is sent to that service** over [transport]. The
  /// private key never leaves the device.
  ///
  /// ```dart
  /// final raw = await session.sign(bytes);
  /// final pades = await session.sign(
  ///   bytes,
  ///   format: SignatureFormat.pades,
  ///   transport: myTransport,
  /// );
  /// ```
  ///
  /// Throws [CertificateError], or [TriphaseException] when the service
  /// exchange fails.
  Future<Uint8List> sign(
    Uint8List data, {
    CertSignAlgorithm algorithm = CertSignAlgorithm.sha256rsa,
    SignatureFormat? format,
    TriphaseTransport? transport,
    Uri? serviceUrl,
    String extraParams = TriphaseRequests.defaultExtraParams,
  }) {
    if (format == null) {
      return _signPkcs1(data, algorithm);
    }
    if (transport == null) {
      throw ArgumentError.value(
        transport,
        'transport',
        'an advanced signature needs one: this package does no network I/O',
      );
    }
    return TriphaseClient(transport: transport, serviceUrl: serviceUrl).sign(
      document: data,
      certificateBase64: certificate.signingChain.map(base64.encode).join(','),
      format: format,
      algorithm: algorithm.triphaseAlgorithm,
      extraParams: extraParams,
      signPkcs1: (payload) => _signPkcs1(payload, algorithm),
    );
  }

  Future<Uint8List> _signPkcs1(Uint8List data, CertSignAlgorithm algorithm) =>
      _platform.signWithCertificate(
        certificate.serialNumber,
        data,
        algorithm: algorithm,
      );

  /// Deletes this certificate from the device keystore.
  Future<void> delete() =>
      _platform.deleteCertificateBySerialNumber(certificate.serialNumber);

  /// Clears the default selection (does not delete the certificate).
  Future<void> clear() => _platform.clearDefaultCertificate();
}
