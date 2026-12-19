import 'package:felectronic_certificates/src/certificate_session.dart';
import 'package:felectronic_certificates/src/picker/certificate_list.dart';
import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the installed certificates in a sheet and lets the user choose one.
///
/// iOS has no system picker, and `selectDefaultCertificate` takes the first
/// certificate there. This asks instead, and explains an empty list.
///
/// The choice becomes the default, so [CertificateSession.fromDefault] finds
/// it on the next launch. Returns `null` if the user dismissed the sheet.
Future<CertificateSession?> showCertificatePicker(
  BuildContext context, {
  String title = 'Choose a certificate',
}) async {
  final certificates = await FelectronicCertificatesPlatform.instance
      .getAllCertificates();
  if (!context.mounted) return null;

  final chosen = await showModalBottomSheet<DeviceCertificate>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => CertificateList(title: title, certificates: certificates),
  );
  if (chosen == null) return null;

  await FelectronicCertificatesPlatform.instance
      .setDefaultCertificateBySerialNumber(chosen.serialNumber);
  return await CertificateSession.fromDefault();
}
