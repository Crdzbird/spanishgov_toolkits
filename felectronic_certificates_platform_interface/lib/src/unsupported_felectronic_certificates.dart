import 'dart:typed_data';

import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';

/// The [FelectronicCertificatesPlatform] of the web and desktop, where there
/// is no implementation yet. Everything throws a [CertificateError].
class UnsupportedFelectronicCertificates
    extends FelectronicCertificatesPlatform {
  static const _error = CertUnknownError(
    'Device certificates are available on Android and iOS only.',
  );

  @override
  Future<List<DeviceCertificate>> getAllCertificates() async => throw _error;

  @override
  Future<DeviceCertificate?> getDefaultCertificate() async => throw _error;

  @override
  Future<DeviceCertificate?> selectDefaultCertificate() async => throw _error;

  @override
  Future<void> setDefaultCertificateBySerialNumber(String serialNumber) async =>
      throw _error;

  @override
  Future<void> clearDefaultCertificate() async => throw _error;

  @override
  Future<Uint8List> signWithDefaultCertificate(
    Uint8List data, {
    CertSignAlgorithm algorithm = CertSignAlgorithm.sha256rsa,
  }) async => throw _error;

  @override
  Future<Uint8List> signWithCertificate(
    String serialNumber,
    Uint8List data, {
    CertSignAlgorithm algorithm = CertSignAlgorithm.sha256rsa,
  }) async => throw _error;

  @override
  Future<void> importCertificate(
    Uint8List pkcs12Data, {
    String? password,
    String? alias,
  }) async => throw _error;

  @override
  Future<void> deleteDefaultCertificate() async => throw _error;

  @override
  Future<void> deleteCertificateBySerialNumber(String serialNumber) async =>
      throw _error;
}
