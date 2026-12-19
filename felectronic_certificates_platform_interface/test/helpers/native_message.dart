import 'dart:typed_data';

import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';

/// Builds a message the way both platforms now do: the keystore supplies
/// the serial, the optional alias, and the DER. Nothing else.
DeviceCertificateMessage nativeMessage(
  Uint8List der, {
  String serialNumber = 'b5a1c3',
  String? alias,
}) => DeviceCertificateMessage(
  serialNumber: serialNumber,
  alias: alias,
  encoded: der,
);
