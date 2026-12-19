# Changelog

## 3.0.0

### Breaking changes

- Requires `felectronic_dnie_platform_interface` 3.0.0.
- `signCades` answers `DSUnsupportedException` (`DnieUnsupportedError`): the
  three-phase CAdES flow is Android only. `sign` is unchanged and still signs
  on the phone.
- NFC missing, or an iOS version without tag reading, fails with
  `DSNfcUnavailableException` (`DnieNfcUnavailableError`) instead of
  `DnieProviderError`.
- `verifyPin` presents the PIN to the card. It used to read the certificate,
  which needs only the CAN, and accept any PIN.

### Added

- Supports Swift Package Manager, so Flutter no longer warns that the plugin
  will stop building. CocoaPods still works.

### Changed

- The plugin adds 48.4 MB to a release app instead of 89 MB. The Java runtime
  it needs was linked twice, into the app and into the plugin's framework; it is
  now linked once, into the app.
- `timeout` is respected, kept to between 3 and 30 seconds as on Android. It
  used to be ignored.
- Commands reach the card exactly as jmulticard wrote them, and it handles every
  status word itself, as on Android.

### Fixed

- The first build after a clean could fail with "Library 'jre_emul' not found",
  and the second succeed.
- Native errors never reached Dart, so a wrong PIN, a timeout, a dismissed NFC
  sheet or a missing entitlement left the call waiting forever. Every operation
  now answers exactly once.
- A wrong CAN is reported as `DnieWrongCanError`, not as an unknown error.
- The card's session keys and decrypted traffic were posted to
  `NotificationCenter`, where any code in the app could read them. Nothing is
  posted or logged now.

- `SignedData.certificate` from `sign` and `readCertificate` was URL-safe
  Base64. It is standard Base64, as on Android, which also lets
  `readCertificateDetails` and `readPersonalData` decode it.

## 2.0.0

### Breaking changes

- Requires `felectronic_dnie_platform_interface` 2.0.0. `FelectronicDnieIOS`
  now extends the shared `MethodChannelFelectronicDnie`.

### Fixed

- 1.0.0 could not link: the j2objc runtime it needs was never shipped. The
  podspec now downloads it on the first `pod install` from the GitHub release
  `j2objc-jre-3.0.0`, verifies it against a pinned SHA-256 before extracting
  anything, and reuses it afterwards. `FELECTRONIC_JRE_URL` points it at a
  mirror.
- Apps building with Swift Package Manager, the default since Flutter 3.47,
  failed: the plugin shipped a template `Package.swift` that SPM cannot build.
  Without it, Flutter builds this plugin through CocoaPods automatically.
- `stopSign()` dropped the pending completions without calling them and left
  the NFC session running. It now fails every pending call with
  `DnieCancelledError` and ends the session.
- The podspec declared a BSD license; the package is MIT.

## 1.0.0

- iOS implementation of DNIe NFC operations via CoreNFC and jmulticard.
- SIGN and AUTH certificate alias selection through the full NFC chain.
- PKCS#1 local signing with SHA-512.
- Card probe via ISO 7816 historical bytes without CAN/PIN.
- Certificate details parsing via SecCertificate APIs.
- Personal data extraction from certificate subject DN.
- PIN retry count parsing from NSError descriptions.
- NFC availability check via NFCTagReaderSession.readingAvailable.
