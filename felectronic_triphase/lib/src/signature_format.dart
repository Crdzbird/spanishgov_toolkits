/// The kind of signature to produce.
///
/// The wire names are lowercase, as the Android client that runs against the
/// real service sends them, whatever the standards call them.
enum SignatureFormat {
  /// CAdES, for any kind of data.
  cades('cades'),

  /// PAdES, for a PDF.
  pades('pades'),

  /// XAdES, for XML.
  xades('xades');

  const SignatureFormat(this.wireName);

  /// The value the service expects in `format=`.
  final String wireName;
}
