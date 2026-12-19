import 'package:felectronic_clave/src/config/clave_config.dart';

/// Convenience extensions on [ClaveConfig].
extension ClaveConfigX on ClaveConfig {
  /// Whether Cl@ve Movil endpoints are configured.
  bool get hasClaveMobileUrls =>
      claveMobileCreateUrl != null &&
      claveMobileCreateUrl!.isNotEmpty &&
      claveMobileValidateUrl != null &&
      claveMobileValidateUrl!.isNotEmpty;

  /// Whether all required fields are non-empty.
  ///
  /// [ClaveConfig.clientSecret] is deliberately not checked: a public client
  /// has none, and requiring one would report a correctly configured native
  /// app as invalid.
  bool get isValid =>
      discoveryUrl.isNotEmpty &&
      clientId.isNotEmpty &&
      redirectUri.isNotEmpty &&
      userInfoUrl.isNotEmpty &&
      logoutUrl.isNotEmpty;
}
