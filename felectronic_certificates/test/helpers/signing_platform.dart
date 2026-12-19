import 'dart:typed_data';

import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

/// Stands in for the device. Only the two entry points the signing path uses
/// are meaningful; the rest satisfy the interface.
class SigningPlatform extends FelectronicCertificatesPlatform
    with MockPlatformInterfaceMixin {
  static final signature = Uint8List.fromList([0xAA, 0xBB, 0xCC]);

  /// Chosen so its base64 contains both '+' and '/', which must be rewritten
  /// before reaching the request body.
  static final certificateDer = Uint8List.fromList([
    0x30,
    0x82,
    0xFB,
    0xFF,
    0xBF,
  ]);

  /// An intermediate and a root, as a keystore would supply them.
  static final intermediateDer = Uint8List.fromList([0x30, 0x82, 0x11, 0x22]);
  static final rootDer = Uint8List.fromList([0x30, 0x82, 0x33, 0x44]);

  /// Whether the platform can build a chain. Some keystores cannot.
  bool hasChain = true;

  /// Everything handed to the private key, in order.
  final List<Uint8List> signedPayloads = [];

  /// Whether a default certificate is selected on the device.
  bool hasDefault = true;

  DeviceCertificate get _certificate => DeviceCertificate(
    serialNumber: '0a1b',
    holderName: 'Test Holder',
    issuerName: 'Test CA',
    expirationDate: DateTime.utc(2030),
    usages: const [],
    encoded: certificateDer,
    chain: hasChain ? [certificateDer, intermediateDer, rootDer] : const [],
  );

  @override
  Future<DeviceCertificate?> getDefaultCertificate() async =>
      hasDefault ? _certificate : null;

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
  }) async {
    signedPayloads.add(data);
    return signature;
  }

  @override
  Future<List<DeviceCertificate>> getAllCertificates() async => [_certificate];

  @override
  Future<DeviceCertificate?> selectDefaultCertificate() async => _certificate;

  @override
  Future<void> setDefaultCertificateBySerialNumber(String serialNumber) async {}

  @override
  Future<void> clearDefaultCertificate() async {}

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
