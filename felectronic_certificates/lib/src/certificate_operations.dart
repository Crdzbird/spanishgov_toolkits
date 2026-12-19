import 'dart:typed_data';

import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';

FelectronicCertificatesPlatform get _platform =>
    FelectronicCertificatesPlatform.instance;

/// Returns all certificates stored on the device.
Future<List<DeviceCertificate>> getAllCertificates() =>
    _platform.getAllCertificates();

/// Returns the currently selected default certificate, if any.
Future<DeviceCertificate?> getDefaultCertificate() =>
    _platform.getDefaultCertificate();

/// Opens a native certificate picker and returns the selected certificate.
Future<DeviceCertificate?> selectDefaultCertificate() =>
    _platform.selectDefaultCertificate();

/// Sets the default certificate by its [serialNumber].
Future<void> setDefaultCertificateBySerialNumber(String serialNumber) =>
    _platform.setDefaultCertificateBySerialNumber(serialNumber);

/// Clears the default certificate selection.
Future<void> clearDefaultCertificate() => _platform.clearDefaultCertificate();

/// Imports a PKCS#12 (.p12/.pfx) file into the device keystore.
///
/// [password] is `null` for a file that has none, and [alias] an optional
/// label. Android installs the file on a system screen that asks for the
/// password again, and only lets this app use the certificate once the user
/// has chosen it with [selectDefaultCertificate].
///
/// Throws a [CertificateError] subclass on failure.
Future<void> importCertificate(
  Uint8List pkcs12Data, {
  String? password,
  String? alias,
}) => _platform.importCertificate(pkcs12Data, password: password, alias: alias);

/// Deletes the currently selected default certificate.
///
/// On Android only the user can: this opens the settings screen where they do.
///
/// Throws a [CertificateError] subclass on failure.
Future<void> deleteDefaultCertificate() => _platform.deleteDefaultCertificate();

/// Deletes a certificate identified by its [serialNumber].
///
/// Throws a [CertificateError] subclass on failure.
Future<void> deleteCertificateBySerialNumber(String serialNumber) =>
    _platform.deleteCertificateBySerialNumber(serialNumber);
