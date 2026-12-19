import 'package:felectronic_certificates/src/apple_certificates.dart';
import 'package:material_ui/material_ui.dart';

/// Why the picker has nothing to offer.
final class NoCertificates extends StatelessWidget {
  /// Explains an empty certificate store.
  const factory NoCertificates({Key? key}) = NoCertificates._;

  const NoCertificates._({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Text(
      AppleCertificates.isSupported
          ? AppleCertificates.emptyKeychainExplanation
          : 'No certificates are available on this device.',
      style: Theme.of(context).textTheme.bodyMedium,
    ),
  );
}
