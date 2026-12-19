# Changelog

## 1.0.0

- The @firma three-phase signing protocol in pure Dart: pre-sign, sign,
  post-sign, producing CAdES, PAdES and XAdES envelopes.
- Network and private key are both caller-supplied, so the package performs no
  I/O, holds no key material, and runs on every platform, the web included.
- Typed failures distinguishing transport, service and protocol errors,
  including the service's `ERR-` responses that arrive with HTTP 200, and an
  `OK` that carries no signature.
- Signs every payload of a session that has several.
