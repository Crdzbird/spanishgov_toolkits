# Changelog

## 1.1.0

### Added

- `getValidToken`: an access token that has not expired, refreshed only if it
  has to be.
- `ClaveConfig.authorizationUrl` and `tokenUrl`. With both, login and refresh no
  longer fetch the discovery document every time.
- `ClaveAuthResult.issuedAt`.

### Changed

- `validateToken` makes one request instead of two while the token is fresh.
- Nothing in the package uses `dart:io`, so it compiles for the web. Where
  `flutter_appauth` has no implementation, `login` throws a `ClaveError`.

### Fixed

- Sessions were lost: the refresh token a server rotates was not stored, and two
  calls refreshing at the same time spent it twice and logged the user out.
- A refresh that failed for a reason other than a spent refresh token, such as
  `temporarily_unavailable`, logged the user out. It now throws, and the session
  stays.
- A login with no refresh token kept the one of the session before, which could
  be another user's.
- `logout` forgets the tokens before it tells the server, not after waiting up
  to 30 seconds for it, and forgets the document too.
- Losing the connection ended Cl@ve Movil polling. It goes on until the timeout.
- Cancelling the subscription to a poll could still send a request and log in.
- `refreshToken` allows an insecure test gateway when the configuration does.
- `ClaveAuthResult.expiresAt` moved forward each time it was read.
- Dates such as `31-02-2026` are not valid contrast dates.

### Requirements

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
