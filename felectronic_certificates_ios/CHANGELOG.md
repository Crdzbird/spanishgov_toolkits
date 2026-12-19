# Changelog

## 1.1.0

- Adds `signWithCertificate`, which signs with a certificate by its serial
  number.
- Supports Swift Package Manager.
- The Keychain is read off the main thread, and looking a certificate up no
  longer evaluates the trust chain of every other one, which could use the
  network.
- `setDefaultCertificateBySerialNumber` fails with `CertificateNotFound` for a
  serial number the Keychain does not have.
- The podspec declared a BSD license; the package is MIT.

## 1.0.0

- iOS implementation using Security.framework (no external dependencies).
- PKCS#12 import via SecPKCS12Import with Keychain storage.
- Certificate listing via SecItemCopyMatching with access group support.
- Signing via SecKeyCreateSignature with RSA and ECDSA algorithms.
- Trust chain validation via SecTrustEvaluateWithError.
- Public key extraction for server-side validation.
- Certificate deletion by serial number.
- Default selection persistence via UserDefaults.
