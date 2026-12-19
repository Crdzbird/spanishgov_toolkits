import 'package:felectronic_dnie_platform_interface/src/models/certificate_info.dart';
import 'package:felectronic_dnie_platform_interface/src/models/personal_data.dart';
import 'package:felectronic_x509/felectronic_x509.dart';

/// Reads a DNIe's own fields out of its [X509Certificate].
extension DnieCertificateX on X509Certificate {
  static final _commonName = RegExp(r'^([^,(]*)(?:,([^(]*))?(?:\(([^)]*)\))?');

  /// The holder's NIF, without the `IDCES-` prefix newer cards write.
  String get nif => subject.serialNumber.replaceFirst('IDCES-', '');

  /// The certificate's names, validity and serial number.
  CertificateInfo toCertificateInfo() => CertificateInfo(
    subjectCommonName: subject.commonName,
    subjectSerialNumber: nif,
    issuerCommonName: issuer.commonName,
    issuerOrganization: issuer.organization,
    notValidBefore: notValidBefore,
    notValidAfter: notValidAfter,
    serialNumber: serialNumber.toLowerCase(),
    isCurrentlyValid: isCurrentlyValid,
  );

  /// The holder, from a common name written as
  /// `SURNAME1 SURNAME2, NAME (FIRMA)`.
  PersonalData toPersonalData() {
    final match = _commonName.firstMatch(subject.commonName);
    final surnames = match?.group(1)?.trim() ?? '';
    final givenName = match?.group(2)?.trim() ?? '';
    return PersonalData(
      fullName: '$givenName $surnames'.trim(),
      givenName: givenName,
      surnames: surnames,
      nif: nif,
      country: subject.country,
      certificateType: match?.group(3)?.trim() ?? '',
    );
  }
}
