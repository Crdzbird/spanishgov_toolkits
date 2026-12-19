import 'package:felectronic_dnie_platform_interface/felectronic_dnie_platform_interface.dart';
import 'package:flutter/services.dart';

/// A host API whose card always answers with the same certificate.
final class CertificateApi extends FelectronicDnieHostApi {
  CertificateApi(this._certificate);

  final String _certificate;
  final calls = <String>[];
  PlatformException? error;

  @override
  Future<DnieSignedDataMessage> readCertificate(
    String can,
    String pin,
    int timeout,
    String certificateType,
  ) async {
    calls.add('$can $pin $timeout $certificateType');
    if (error case final error?) throw error;
    return DnieSignedDataMessage(
      signedData: Uint8List(0),
      signedDataBase64: '',
      certificate: _certificate,
    );
  }
}
