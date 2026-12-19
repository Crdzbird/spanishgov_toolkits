# Changelog

## 1.1.0

- Adds `signWithCertificate`, which signs with a certificate by its serial
  number. Custom platforms that do not implement it throw `UnimplementedError`.
- Exports `MethodChannelFelectronicCertificates`, so that platform
  implementations can extend it, as Android and iOS now do.
- Adds `UnsupportedFelectronicCertificates`, the platform of the web and desktop,
  where every operation throws a `CertificateError` that says so.
- The bindings are regenerated with Pigeon 31.1. Nothing else changes on the
  wire.

## 1.0.0

- Pigeon-based type-safe platform interface for device certificate management.
- List, select, import, sign, and delete PKCS#12 certificates.
- DeviceCertificate model with key usage flags and DER-encoded bytes.
- CertSignAlgorithm enum: SHA-256/384/512 with RSA and ECDSA.
- Typed error hierarchy with 7 error subclasses.
- DeviceCertificateX extensions for expiry status and usage queries.
- X.509 certificate parsing via parsed extension.
