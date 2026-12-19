import 'dart:typed_data';

import 'package:felectronic_certificates/src/certificate_session.dart';
import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:felectronic_triphase/felectronic_triphase.dart';

FelectronicCertificatesPlatform get _platform =>
    FelectronicCertificatesPlatform.instance;

/// Signs [data] with the default certificate.
///
/// With no [format] this is a bare PKCS#1 signature, made on the device. With
/// one it is a CAdES, PAdES or XAdES signature through the @firma service, and
/// **[data] is sent to that service** over [transport], which is then required.
/// The private key never leaves the device.
///
/// ```dart
/// final raw = await signWithDefaultCertificate(bytes);
/// final xades = await signWithDefaultCertificate(
///   bytes,
///   format: SignatureFormat.xades,
///   transport: myTransport,
/// );
/// ```
///
/// Throws [CertificateError], or [TriphaseException] when the service exchange
/// fails.
Future<Uint8List> signWithDefaultCertificate(
  Uint8List data, {
  CertSignAlgorithm algorithm = CertSignAlgorithm.sha256rsa,
  SignatureFormat? format,
  TriphaseTransport? transport,
  Uri? serviceUrl,
  String extraParams = TriphaseRequests.defaultExtraParams,
}) async {
  if (format == null) {
    return await _platform.signWithDefaultCertificate(
      data,
      algorithm: algorithm,
    );
  }
  final session = await CertificateSession.fromDefault();
  if (session == null) {
    throw StateError(
      'an advanced signature needs a default certificate, and none is set',
    );
  }
  return await session.sign(
    data,
    algorithm: algorithm,
    format: format,
    transport: transport,
    serviceUrl: serviceUrl,
    extraParams: extraParams,
  );
}

/// Signs [data] with the certificate [serialNumber] names, whichever one is the
/// default: a bare PKCS#1 signature, made on the device.
///
/// Throws [CertNotFoundError] if the device has no such certificate.
Future<Uint8List> signWithCertificate(
  String serialNumber,
  Uint8List data, {
  CertSignAlgorithm algorithm = CertSignAlgorithm.sha256rsa,
}) => _platform.signWithCertificate(serialNumber, data, algorithm: algorithm);
