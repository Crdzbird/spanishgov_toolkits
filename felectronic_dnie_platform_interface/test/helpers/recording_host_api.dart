import 'package:felectronic_dnie_platform_interface/felectronic_dnie_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class RecordingHostApi implements FelectronicDnieHostApi {
  DnieSignedDataMessage? signResult;
  PlatformException? signError;
  String? lastSignCan;
  String? lastSignPin;
  String? lastSignCertificateType;

  DnieSignedDataMessage? readCertificateResult;
  String? lastReadCertCan;
  String? lastReadCertPin;
  int? lastReadCertTimeout;
  String? lastReadCertCertificateType;

  DnieCardProbeMessage? probeCardResult;
  DnieNfcStatusMessage? nfcStatusResult;
  bool stopSignCalled = false;
  bool verifyPinCalled = false;
  String? lastVerifyPinCertificateType;

  @override
  // ignore: non_constant_identifier_names, Pigeon-generated field name.
  BinaryMessenger? get pigeonVar_binaryMessenger => null;

  @override
  // ignore: non_constant_identifier_names, Pigeon-generated field name.
  String get pigeonVar_messageChannelSuffix => '';

  @override
  Future<DnieSignedDataMessage> sign(
    Uint8List data,
    String can,
    String pin,
    int timeout,
    String certificateType,
  ) async {
    lastSignCan = can;
    lastSignPin = pin;
    lastSignCertificateType = certificateType;
    if (signError != null) throw signError!;
    return signResult!;
  }

  @override
  Future<DnieSignedDataMessage> signCades(
    Uint8List data,
    String can,
    String pin,
    int timeout,
    String certificateType,
  ) => throw UnimplementedError('Covered by sign_cades_test.dart');

  @override
  Future<void> stopSign() async {
    stopSignCalled = true;
  }

  @override
  Future<DnieSignedDataMessage> readCertificate(
    String can,
    String pin,
    int timeout,
    String certificateType,
  ) async {
    lastReadCertCan = can;
    lastReadCertPin = pin;
    lastReadCertTimeout = timeout;
    lastReadCertCertificateType = certificateType;
    return readCertificateResult!;
  }

  @override
  Future<DnieCardProbeMessage> probeCard(int timeout) async => probeCardResult!;

  @override
  Future<void> verifyPin(
    String can,
    String pin,
    int timeout,
    String certificateType,
  ) async {
    verifyPinCalled = true;
    lastVerifyPinCertificateType = certificateType;
  }

  @override
  Future<DnieNfcStatusMessage> checkNfcAvailability() async => nfcStatusResult!;
}
