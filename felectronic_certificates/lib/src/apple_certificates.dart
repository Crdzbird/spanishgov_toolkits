import 'package:felectronic_certificates/src/certificate_session.dart';
import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter/foundation.dart';

/// Certificate handling that only applies to Apple platforms.
///
/// Android's `KeyChain` can hand an app a certificate the system holds, once
/// the user agrees. iOS has no equivalent: an app only sees what is in its own
/// keychain. A certificate installed as a configuration profile works in
/// Safari and Mail, and is still invisible here, so `getAllCertificates`
/// returns an empty list.
///
/// So on iOS a certificate has to be imported into the app itself, which
/// [AppleCertificates.importAndSelect] does in one call.
abstract final class AppleCertificates {
  /// Whether the current platform is one this class applies to: iOS or
  /// macOS, and never the web.
  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  /// Imports the PKCS#12 file [pkcs12] and makes it the default.
  ///
  /// An empty [password] counts as none. [alias] is an optional label, for
  /// which the file name is a reasonable choice.
  ///
  /// Throws [UnsupportedError] on other platforms,
  /// [CertIncorrectPasswordError], [CertAlreadyExistsError], or
  /// [CertNotFoundError] if the keychain took the file and did not keep it.
  static Future<CertificateSession> importAndSelect(
    Uint8List pkcs12, {
    String? password,
    String? alias,
  }) async {
    if (!isSupported) {
      throw UnsupportedError(
        'AppleCertificates.importAndSelect is iOS and macOS only. On Android '
        'use importCertificate and selectDefaultCertificate, which can also '
        'reach credentials the system holds.',
      );
    }
    final platform = FelectronicCertificatesPlatform.instance;
    final before = await platform.getAllCertificates();
    await platform.importCertificate(
      pkcs12,
      password: (password?.isEmpty ?? true) ? null : password,
      alias: alias,
    );
    final imported = _findImported(
      before: before,
      after: await platform.getAllCertificates(),
      alias: alias,
    );
    if (imported == null) throw const CertNotFoundError();
    await platform.setDefaultCertificateBySerialNumber(imported.serialNumber);
    final session = await CertificateSession.fromDefault();
    if (session == null) throw const CertNotFoundError();
    return session;
  }

  /// The certificate that was not there before, or failing that the one with
  /// [alias], or the only one.
  static DeviceCertificate? _findImported({
    required List<DeviceCertificate> before,
    required List<DeviceCertificate> after,
    required String? alias,
  }) =>
      after.where((c) => !before.contains(c)).firstOrNull ??
      after.where((c) => alias != null && c.alias == alias).firstOrNull ??
      (after.length == 1 ? after.single : null);

  /// Why the keychain may be empty, to show to a user.
  static String get emptyKeychainExplanation =>
      "No certificates in this app's keychain.\n\n"
      'A certificate installed as a configuration profile (Settings, General, '
      'VPN & Device Management) does not count: iOS keeps it in '
      'the system keychain, and an app cannot read identities from there. '
      'That is a platform rule, not a limitation of this plugin.\n\n'
      'Import the .p12 the profile was created from.';
}
