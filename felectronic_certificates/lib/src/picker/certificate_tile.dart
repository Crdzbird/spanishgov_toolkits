import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:material_ui/material_ui.dart';

/// One certificate in the picker. Tapping it closes the sheet with it.
///
/// An expired certificate is marked rather than left out, which would look
/// like a failed import.
final class CertificateTile extends StatelessWidget {
  /// Shows [certificate].
  const factory CertificateTile(DeviceCertificate certificate, {Key? key}) =
      CertificateTile._;

  const CertificateTile._(this.certificate, {super.key});

  /// The certificate shown.
  final DeviceCertificate certificate;

  @override
  Widget build(BuildContext context) {
    final expired = certificate.isExpired;
    return ListTile(
      leading: Icon(
        expired ? Icons.gpp_bad : Icons.verified_user,
        color: expired ? Theme.of(context).colorScheme.error : null,
      ),
      title: Text(certificate.displayName),
      subtitle: Text('${certificate.issuerName}\n${certificate.expiryStatus}'),
      isThreeLine: true,
      onTap: () => Navigator.of(context).pop(certificate),
    );
  }
}
