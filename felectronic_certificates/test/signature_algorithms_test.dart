import 'package:felectronic_certificates/felectronic_certificates.dart';
import 'package:flutter_test/flutter_test.dart';

/// Advanced signatures from an electronic certificate.
///
/// The point of these is the seam between two independently-written
/// vocabularies: `CertSignAlgorithm`, which the platform channel speaks, and
/// the service's Java spelling. Nothing else checks that they agree, and a
/// mismatch produces a signature the service accepts and a verifier later
/// rejects.
void main() {
  group('algorithm mapping', () {
    /// Every value must map, and map to the right spelling. The extension uses
    /// an exhaustive switch, so a new enum value breaks the build rather than
    /// reaching the service as something it does not recognize: this pins
    /// the values themselves.
    test('each platform algorithm maps to the service spelling', () {
      expect(
        CertSignAlgorithm.sha256rsa.triphaseAlgorithm.wireName,
        'SHA256withRSA',
      );
      expect(
        CertSignAlgorithm.sha384rsa.triphaseAlgorithm.wireName,
        'SHA384withRSA',
      );
      expect(
        CertSignAlgorithm.sha512rsa.triphaseAlgorithm.wireName,
        'SHA512withRSA',
      );
      expect(
        CertSignAlgorithm.sha256ec.triphaseAlgorithm.wireName,
        'SHA256withECDSA',
      );
      expect(
        CertSignAlgorithm.sha384ec.triphaseAlgorithm.wireName,
        'SHA384withECDSA',
      );
      expect(
        CertSignAlgorithm.sha512ec.triphaseAlgorithm.wireName,
        'SHA512withECDSA',
      );
    });

    test('every platform algorithm is covered', () {
      for (final algorithm in CertSignAlgorithm.values) {
        expect(algorithm.triphaseAlgorithm, isNotNull, reason: '$algorithm');
      }
    });

    /// An EC certificate signed with RSA parameters verifies against nothing.
    test('key type survives the mapping', () {
      expect(
        CertSignAlgorithm.sha256rsa.triphaseAlgorithm.isEllipticCurve,
        isFalse,
      );
      expect(
        CertSignAlgorithm.sha256ec.triphaseAlgorithm.isEllipticCurve,
        isTrue,
      );
    });

    /// The digest strength must not be quietly downgraded in translation.
    test('digest strength is preserved', () {
      for (final algorithm in CertSignAlgorithm.values) {
        final wire = algorithm.triphaseAlgorithm.wireName;
        final expected = switch (algorithm) {
          CertSignAlgorithm.sha256rsa || CertSignAlgorithm.sha256ec => 'SHA256',
          CertSignAlgorithm.sha384rsa || CertSignAlgorithm.sha384ec => 'SHA384',
          CertSignAlgorithm.sha512rsa || CertSignAlgorithm.sha512ec => 'SHA512',
        };
        expect(wire, startsWith(expected), reason: '$algorithm');
      }
    });
  });
}
