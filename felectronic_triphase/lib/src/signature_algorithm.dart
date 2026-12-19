/// Digest and signature algorithm pair.
///
/// The wire names are Java's, which the service matches on.
enum SignatureAlgorithm {
  /// SHA-256 with RSA.
  sha256withRsa('SHA256withRSA'),

  /// SHA-384 with RSA.
  sha384withRsa('SHA384withRSA'),

  /// SHA-512 with RSA.
  sha512withRsa('SHA512withRSA'),

  /// SHA-256 with ECDSA.
  sha256withEcdsa('SHA256withECDSA'),

  /// SHA-384 with ECDSA.
  sha384withEcdsa('SHA384withECDSA'),

  /// SHA-512 with ECDSA.
  sha512withEcdsa('SHA512withECDSA');

  const SignatureAlgorithm(this.wireName);

  /// The name the service matches on, in Java's JCA spelling.
  final String wireName;

  /// Whether this names an elliptic-curve key rather than an RSA one.
  bool get isEllipticCurve => wireName.endsWith('withECDSA');
}
