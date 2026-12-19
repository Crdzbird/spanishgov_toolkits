import 'dart:typed_data';

import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

class CertificatesPlatformStub extends FelectronicCertificatesPlatform {
  static final mockCertificate = DeviceCertificate(
    serialNumber: 'abc123',
    holderName: 'GARCIA, JUAN',
    issuerName: 'FNMT',
    expirationDate: DateTime(2030),
    usages: const [CertKeyUsage.signing],
    encoded: Uint8List.fromList([1, 2, 3]),
  );

  @override
  Future<List<DeviceCertificate>> getAllCertificates() async => [
    mockCertificate,
  ];

  @override
  Future<DeviceCertificate?> getDefaultCertificate() async => mockCertificate;

  @override
  Future<DeviceCertificate?> selectDefaultCertificate() async =>
      mockCertificate;

  @override
  Future<void> setDefaultCertificateBySerialNumber(String serialNumber) async {}

  @override
  Future<void> clearDefaultCertificate() async {}

  @override
  Future<Uint8List> signWithDefaultCertificate(
    Uint8List data, {
    CertSignAlgorithm algorithm = CertSignAlgorithm.sha256rsa,
  }) async => Uint8List.fromList([10, 20]);

  @override
  Future<void> importCertificate(
    Uint8List pkcs12Data, {
    String? password,
    String? alias,
  }) async {}

  @override
  Future<void> deleteDefaultCertificate() async {}

  @override
  Future<void> deleteCertificateBySerialNumber(String serialNumber) async {}
}
