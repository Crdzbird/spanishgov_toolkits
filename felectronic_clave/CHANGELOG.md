# Changelog

## 1.1.0

- Requires Flutter 3.44 and Dart 3.12, iOS 15 and macOS 12, as
  `flutter_appauth` 13 does.
- Uses `flutter_secure_storage` 11, which reads what 1.0.0 stored.

## 1.0.0

- OAuth/OIDC authentication via ClaveRepository with 5 Clave methods.
- Clave Movil flow: notification code creation and polling validation.
- ClaveMobilePoller stream for declarative polling.
- Token management: store, refresh, validate, backup/restore for LOA elevation.
- DocumentValidator for DNI/NIE format and checksum validation.
- ClaveValidationError enum for document and contrast validation.
- String extensions: isValidDni, isValidNie, validateDocument(), validateContrast().
- ClaveAuthResultX, ClaveMobileSessionX, ClaveConfigX convenience extensions.
- JwtParser for lightweight JWT payload extraction.
- Typed error hierarchy with 8 error subclasses.
