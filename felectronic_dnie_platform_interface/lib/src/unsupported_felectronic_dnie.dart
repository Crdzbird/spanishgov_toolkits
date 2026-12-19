import 'dart:typed_data';

import 'package:felectronic_dnie_platform_interface/felectronic_dnie_platform_interface.dart';

/// The [FelectronicDniePlatform] of the web and desktop, which cannot read a
/// card.
///
/// There is no NFC to report, so `checkNfcAvailability` answers as a phone
/// without NFC does, and everything else throws [DnieUnsupportedError].
class UnsupportedFelectronicDnie extends FelectronicDniePlatform {
  static const _error = DnieUnsupportedError(
    'Reading a DNIe needs NFC, which is available on Android and iOS only.',
  );

  @override
  Future<NfcStatus> checkNfcAvailability() async =>
      const NfcStatus(isAvailable: false, isEnabled: false);

  @override
  Future<void> stopSign() async {}

  @override
  Future<CardProbeResult> probeCard({
    Duration timeout = dnieDefaultTimeout,
  }) async => throw _error;

  @override
  Future<SignedData> sign({
    required Uint8List data,
    required String can,
    required String pin,
    Duration timeout = dnieDefaultTimeout,
    DnieCertificateType certificateType = DnieCertificateType.sign,
  }) async => throw _error;

  @override
  Future<SignedData> signCades({
    required Uint8List data,
    required String can,
    required String pin,
    Duration timeout = dnieDefaultTimeout,
    DnieCertificateType certificateType = DnieCertificateType.sign,
  }) async => throw _error;

  @override
  Future<SignedData> readCertificate({
    required String can,
    required String pin,
    Duration timeout = dnieDefaultTimeout,
    DnieCertificateType certificateType = DnieCertificateType.sign,
  }) async => throw _error;

  @override
  Future<CertificateInfo> readCertificateDetails({
    required String can,
    required String pin,
    Duration timeout = dnieDefaultTimeout,
    DnieCertificateType certificateType = DnieCertificateType.sign,
  }) async => throw _error;

  @override
  Future<PersonalData> readPersonalData({
    required String can,
    required String pin,
    Duration timeout = dnieDefaultTimeout,
    DnieCertificateType certificateType = DnieCertificateType.sign,
  }) async => throw _error;

  @override
  Future<void> verifyPin({
    required String can,
    required String pin,
    Duration timeout = dnieDefaultTimeout,
    DnieCertificateType certificateType = DnieCertificateType.sign,
  }) async => throw _error;
}
