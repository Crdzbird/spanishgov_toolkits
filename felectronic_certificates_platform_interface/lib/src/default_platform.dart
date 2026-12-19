import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter/foundation.dart';

/// What this platform uses until an implementation registers itself.
FelectronicCertificatesPlatform defaultCertificatesPlatform() =>
    switch (defaultTargetPlatform) {
      TargetPlatform.android ||
      TargetPlatform.iOS when !kIsWeb => MethodChannelFelectronicCertificates(),
      _ => UnsupportedFelectronicCertificates(),
    };
