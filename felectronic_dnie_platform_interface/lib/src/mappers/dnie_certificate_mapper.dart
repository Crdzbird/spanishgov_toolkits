import 'package:felectronic_dnie_platform_interface/src/errors/dnie_error.dart';
import 'package:felectronic_dnie_platform_interface/src/extensions/signed_data_x.dart';
import 'package:felectronic_dnie_platform_interface/src/models/signed_data.dart';
import 'package:felectronic_x509/felectronic_x509.dart';

/// Decodes the certificate a card answered with.
extension DnieCertificateMapper on Future<SignedData> {
  /// The certificate in this reply, failing with a [DnieUnknownError] if it
  /// cannot be read.
  Future<X509Certificate> toCertificate() async {
    final certificate = (await this).parsedCertificate;
    if (certificate == null) {
      throw const DnieUnknownError('The DNIe certificate cannot be read.');
    }
    return certificate;
  }
}
