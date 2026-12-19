# Changelog

## 1.1.0

- Uses Android's KeyChain directly instead of the CertificateSigner AAR, so apps
  no longer include a `:certificate-signer` module, and the minimum is API 24
  instead of 28.
- **Security:** importing a certificate showed its password on screen. The
  plugin passed the password as the certificate's suggested name, so the system
  installer displayed it, and stored the certificate under it unless the user
  changed the name. If you imported certificates with 1.0.0, check their names in
  the system settings.
- `importCertificate` reports what happened. It used to succeed as soon as the
  installer opened, even if the user then cancelled. A wrong password is reported
  before the installer opens.
- Adds `signWithCertificate`, and signs with the certificate that was set as the
  default rather than the last one picked.
- An unknown serial number is `CertificateNotFound`, rather than accepted.
- Requires Flutter 3.44 and Dart 3.12.
- Migrates to built-in Kotlin: the plugin no longer applies the Kotlin Gradle
  Plugin, so apps stop warning about it and keep building once Flutter
  refuses plugins that apply it. Apps with built-in Kotlin on or off both
  build.
- `kotlin-stdlib` matches the Kotlin compiler, 2.4.20.
- Compiles against Android 16 (API 36) with coroutines 1.11.0, and no longer
  brings in Core KTX or AppCompat, which nothing used.

## 1.0.0

- Android implementation using CertificateSigner AAR and Android KeyChain API.
- System certificate picker via KeyChain.choosePrivateKeyAlias().
- Certificate import via CertificateSigner.importCertificate().
- Signing via AAR with KeyChain API fallback.
- Known-alias tracking in SharedPreferences for certificate listing.
- Set default by serial number via alias resolution.
