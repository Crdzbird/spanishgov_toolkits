import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:felectronic_triphase/felectronic_triphase.dart';

/// Maps this package's algorithms to the names the signing service uses.
///
/// There is no default, so a new algorithm does not compile until it has one.
extension CertSignAlgorithmTriphase on CertSignAlgorithm {
  /// The name the signing service expects.
  SignatureAlgorithm get triphaseAlgorithm => switch (this) {
    CertSignAlgorithm.sha256rsa => SignatureAlgorithm.sha256withRsa,
    CertSignAlgorithm.sha384rsa => SignatureAlgorithm.sha384withRsa,
    CertSignAlgorithm.sha512rsa => SignatureAlgorithm.sha512withRsa,
    CertSignAlgorithm.sha256ec => SignatureAlgorithm.sha256withEcdsa,
    CertSignAlgorithm.sha384ec => SignatureAlgorithm.sha384withEcdsa,
    CertSignAlgorithm.sha512ec => SignatureAlgorithm.sha512withEcdsa,
  };
}
