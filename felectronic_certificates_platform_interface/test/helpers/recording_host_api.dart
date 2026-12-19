import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class RecordingHostApi implements FelectronicCertificatesHostApi {
  String? lastSignSerial;
  List<DeviceCertificateMessage?>? allCertificatesResult;
  DeviceCertificateMessage? defaultCertificateResult;
  DeviceCertificateMessage? selectCertificateResult;
  Uint8List? signResult;
  PlatformException? signError;
  PlatformException? importError;

  String? lastSetSerial;
  bool clearDefaultCalled = false;
  CertSignAlgorithmMessage? lastSignAlgorithm;
  String? lastImportPassword;
  String? lastImportAlias;
  bool deleteDefaultCalled = false;
  String? lastDeleteSerial;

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
      defaultCertificateResult;

  @override
  Future<DeviceCertificateMessage?> selectDefaultCertificate() async =>
      selectCertificateResult;

  @override
  Future<void> setDefaultCertificateBySerialNumber(String serialNumber) async {
    lastSetSerial = serialNumber;
  }

  @override
  Future<void> clearDefaultCertificate() async {
    clearDefaultCalled = true;
  }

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
    if (signError != null) throw signError!;
    return signResult!;
  }

  @override
  Future<void> importCertificate(
    Uint8List pkcs12Data,
    String? password,
    String? alias,
  ) async {
    lastImportPassword = password;
    lastImportAlias = alias;
    if (importError != null) throw importError!;
  }

  @override
  Future<void> deleteDefaultCertificate() async {
    deleteDefaultCalled = true;
  }

  @override
  Future<void> deleteCertificateBySerialNumber(String serialNumber) async {
    lastDeleteSerial = serialNumber;
  }
}
