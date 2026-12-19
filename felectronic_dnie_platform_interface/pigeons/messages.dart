import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/generated/messages.g.dart',
    kotlinOut:
        '../felectronic_dnie_android/android/src/main/kotlin/es/gob/electronic_dnie/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'es.gob.electronic_dnie'),
    swiftOut:
        '../felectronic_dnie_ios/ios/felectronic_dnie_ios/Sources/felectronic_dnie_ios/Messages.g.swift',
  ),
)
/// Result of a successful DNIe signing or certificate-reading operation.
class DnieSignedDataMessage {
  DnieSignedDataMessage({
    required this.signedData,
    required this.signedDataBase64,
    required this.certificate,
  });

  final Uint8List signedData;
  final String signedDataBase64;
  final String certificate;
}

/// Result of a card probe operation (no PIN required).
class DnieCardProbeMessage {
  DnieCardProbeMessage({
    required this.isValidDnie,
    required this.atrHex,
    required this.tagId,
  });

  /// Whether the detected card is a valid Spanish DNIe.
  final bool isValidDnie;

  /// Historical bytes from the card as a hex string.
  final String atrHex;

  /// Tag UID / identifier as a hex string.
  final String tagId;
}

/// NFC hardware status of the device.
class DnieNfcStatusMessage {
  DnieNfcStatusMessage({
    required this.isAvailable,
    required this.isEnabled,
  });

  /// Whether the device has NFC hardware.
  final bool isAvailable;

  /// Whether NFC is enabled in system settings.
  final bool isEnabled;
}

/// Host API for DNIe NFC operations, implemented on Android (Kotlin)
/// and iOS (Swift).
@HostApi()
abstract class FelectronicDnieHostApi {
  /// Signs [data] on the device with the DNIe private key via NFC.
  ///
  /// Answers a raw PKCS#1 v1.5 signature, SHA-512 with RSA, and makes no
  /// network call. [certificateType] selects which certificate to use:
  /// `'SIGN'` or `'AUTH'`.
  @async
  DnieSignedDataMessage sign(
    Uint8List data,
    String can,
    String pin,
    int timeout,
    String certificateType,
  );

  /// Signs [data] as CAdES through the three-phase protocol, which sends
  /// [data] and the certificate chain to the remote signing service.
  ///
  /// [certificateType] selects which certificate to use: `'SIGN'` or `'AUTH'`.
  @async
  DnieSignedDataMessage signCades(
    Uint8List data,
    String can,
    String pin,
    int timeout,
    String certificateType,
  );

  /// Stops an in-progress NFC signing operation.
  @async
  void stopSign();

  /// Reads the certificate from the DNIe without signing data.
  ///
  /// [certificateType] selects which certificate to read: `'SIGN'` or `'AUTH'`.
  @async
  DnieSignedDataMessage readCertificate(
    String can,
    String pin,
    int timeout,
    String certificateType,
  );

  /// Probes an NFC card to check if it is a valid DNIe.
  /// No CAN or PIN required.
  @async
  DnieCardProbeMessage probeCard(int timeout);

  /// Presents the PIN to the card without signing. A wrong one uses up an
  /// attempt.
  ///
  /// [certificateType] selects which certificate: `'SIGN'` or `'AUTH'`.
  @async
  void verifyPin(
    String can,
    String pin,
    int timeout,
    String certificateType,
  );

  /// Checks if NFC hardware is available and enabled.
  @async
  DnieNfcStatusMessage checkNfcAvailability();
}
