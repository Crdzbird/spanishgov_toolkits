# Changelog

## 1.1.0

### Added

- `X509Name.values`, `entries` and `fromEntries`, for attributes that appear more
  than once. `distinguishedName` includes them all; it used to keep the last.

### Changed

- Parsing a certificate is 6 times as fast with an RSA 2048 key, and 13 times with
  an RSA 4096 one.
- A PEM with several certificates gives the first, rather than failing.

### Fixed

- A long INTEGER takes linear time. One of 256 KB, which a malicious certificate
  can contain, took 13.5 seconds and now takes under a tenth of one.
- A certificate with an issuer or subject unique identifier lost all its
  extensions.
- Latin-1 text in the older string types, such as a name with an accent or an
  `n` with a tilde, was garbled.
- Object identifiers under `2.` with a second arc over 39, or with an arc over 64
  bits, were decoded wrong. One that is cut short throws `FormatException`.
- Times with a UTC offset apply it, and an impossible date such as month 13
  throws `FormatException`.
- Equal `X509Name`s have equal hash codes.

## 1.0.0

- Pure Dart ASN.1 DER reader with support for all common tag types.
- X.509 certificate parser from DER, PEM, and base64 input.
- Full subject and issuer Distinguished Name parsing with typed accessors.
- Certificate validity dates, serial number, and signature algorithm extraction.
- Public key algorithm and size detection (RSA, EC).
- Extension parsing: key usage, extended key usage, SAN, basic constraints.
- CRL distribution points and OCSP responder URL extraction.
- Certificate policy OID extraction.
- PEM encoding from DER bytes.
- Zero external dependencies.
