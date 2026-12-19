import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';

/// The Android implementation of [FelectronicCertificatesPlatform].
///
/// The native side speaks the shared Pigeon API, so this only registers it.
class FelectronicCertificatesAndroid
    extends MethodChannelFelectronicCertificates {
  /// Registers this class as [FelectronicCertificatesPlatform.instance].
  static void registerWith() {
    FelectronicCertificatesPlatform.instance = FelectronicCertificatesAndroid();
  }
}
