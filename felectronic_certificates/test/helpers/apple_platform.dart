import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class ApplePlatform extends FelectronicCertificatesPlatform
    with MockPlatformInterfaceMixin {
  final List<DeviceCertificate> certificates = [];
  final List<Uint8List> imported = [];
  String? lastPassword;
  String? defaultSerial;

  /// Simulates importing a certificate the keychain already holds.
  bool duplicateNext = false;

  var _next = 0;

  @override
  Future<void> importCertificate(
    Uint8List pkcs12Data, {
    String? password,
    String? alias,
  }) async {
    imported.add(pkcs12Data);
    lastPassword = password;
    if (duplicateNext) {
      duplicateNext = false;
      return;
    }
    _next++;
    certificates.add(
      DeviceCertificate(
        serialNumber: '000$_next',
        alias: alias,
        holderName: 'Holder $_next',
        issuerName: 'CA',
        expirationDate: DateTime.utc(2030),
        usages: const [],
        encoded: Uint8List.fromList([0x30, _next]),
      ),
    );
  }

  @override
  Future<List<DeviceCertificate>> getAllCertificates() async => certificates;

  @override
  Future<DeviceCertificate?> getDefaultCertificate() async =>
      certificates.where((c) => c.serialNumber == defaultSerial).firstOrNull;

  @override
  Future<void> setDefaultCertificateBySerialNumber(String serialNumber) async {
    defaultSerial = serialNumber;
  }

  @override
  Future<DeviceCertificate?> selectDefaultCertificate() async => null;

  @override
  Future<void> clearDefaultCertificate() async => defaultSerial = null;

  @override
  Future<Uint8List> signWithCertificate(
    String serialNumber,
    Uint8List data, {
    CertSignAlgorithm algorithm = CertSignAlgorithm.sha256rsa,
  }) => signWithDefaultCertificate(data, algorithm: algorithm);

  @override
  Future<Uint8List> signWithDefaultCertificate(
    Uint8List data, {
    CertSignAlgorithm algorithm = CertSignAlgorithm.sha256rsa,
  }) async => Uint8List.fromList([1]);

  @override
  Future<void> deleteDefaultCertificate() async {}

  @override
  Future<void> deleteCertificateBySerialNumber(String serialNumber) async {}
}
