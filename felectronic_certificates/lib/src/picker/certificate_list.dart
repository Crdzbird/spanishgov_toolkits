import 'package:felectronic_certificates/src/picker/certificate_tile.dart';
import 'package:felectronic_certificates/src/picker/no_certificates.dart';
import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:material_ui/material_ui.dart';

/// The sheet `showCertificatePicker` opens.
final class CertificateList extends StatelessWidget {
  /// Lists [certificates] under [title].
  const factory CertificateList({
    required String title,
    required List<DeviceCertificate> certificates,
    Key? key,
  }) = CertificateList._;

  const CertificateList._({
    required this.title,
    required this.certificates,
    super.key,
  });

  /// The heading.
  final String title;

  /// The certificates to choose from.
  final List<DeviceCertificate> certificates;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          if (certificates.isEmpty) const NoCertificates(),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: certificates.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (_, index) => CertificateTile(certificates[index]),
            ),
          ),
        ],
      ),
    ),
  );
}
