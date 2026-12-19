import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Stub host API capturing what crosses the boundary.
class DerivationHostApi implements FelectronicCertificatesHostApi {
  String? lastSignSerial;
  List<DeviceCertificateMessage?>? allCertificatesResult;
  String? lastSetSerial;
  String? lastDeleteSerial;
  CertSignAlgorithmMessage? lastSignAlgorithm;

  @override
  // ignore: non_constant_identifier_names, Pigeon-generated field name.
  BinaryMessenger? get pigeonVar_binaryMessenger => null;

  @override
  // ignore: non_constant_identifier_names, Pigeon-generated field name.
  String get pigeonVar_messageChannelSuffix => '';

  @override
  Future<List<DeviceCertificateMessage?>> getAllCertificates() async =>
      allCertificatesResult ?? [];

  @override
  Future<DeviceCertificateMessage?> getDefaultCertificate() async =>
      throw UnimplementedError();

  @override
  Future<DeviceCertificateMessage?> selectDefaultCertificate() async =>
      throw UnimplementedError();

  @override
  Future<void> setDefaultCertificateBySerialNumber(String serialNumber) async {
    lastSetSerial = serialNumber;
  }

  @override
  Future<void> clearDefaultCertificate() async => throw UnimplementedError();

  @override
  Future<Uint8List> signWithCertificate(
    String serialNumber,
    Uint8List data,
    CertSignAlgorithmMessage algorithm,
  ) {
    lastSignSerial = serialNumber;
    return signWithDefaultCertificate(data, algorithm);
  }

  @override
  Future<Uint8List> signWithDefaultCertificate(
    Uint8List data,
    CertSignAlgorithmMessage algorithm,
  ) async {
    lastSignAlgorithm = algorithm;
    return Uint8List.fromList([9, 9]);
  }

  @override
  Future<void> importCertificate(
    Uint8List pkcs12Data,
    String? password,
    String? alias,
  ) async => throw UnimplementedError();

  @override
  Future<void> deleteDefaultCertificate() async => throw UnimplementedError();

  @override
  Future<void> deleteCertificateBySerialNumber(String serialNumber) async {
    lastDeleteSerial = serialNumber;
  }
}
