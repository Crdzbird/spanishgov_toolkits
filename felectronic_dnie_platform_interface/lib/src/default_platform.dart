import 'package:felectronic_dnie_platform_interface/felectronic_dnie_platform_interface.dart';
import 'package:flutter/foundation.dart';

/// What this platform uses until an implementation registers itself.
FelectronicDniePlatform defaultDniePlatform() =>
    switch (defaultTargetPlatform) {
      TargetPlatform.android ||
      TargetPlatform.iOS when !kIsWeb => MethodChannelFelectronicDnie(),
      _ => UnsupportedFelectronicDnie(),
    };
