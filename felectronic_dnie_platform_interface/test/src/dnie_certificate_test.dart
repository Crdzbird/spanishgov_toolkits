import 'package:felectronic_dnie_platform_interface/felectronic_dnie_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/certificate_api.dart';
import 'helpers/dnie_certificate.dart';

void main() {
  late CertificateApi api;
  late MethodChannelFelectronicDnie platform;

  setUp(() {
    api = CertificateApi(dnieCertificate);
    platform = MethodChannelFelectronicDnie()..api = api;
  });

  test('personal data keeps accents, the given name and the NIF', () async {
    final data = await platform.readPersonalData(can: '123456', pin: 'pin');

    expect(data.surnames, 'MUÑOZ GARCIA');
    expect(data.givenName, 'MARIA JOSE');
    expect(data.fullName, 'MARIA JOSE MUÑOZ GARCIA');
    expect(data.nif, '12345678Z');
    expect(data.country, 'ES');
    expect(data.certificateKind, DnieCertificateType.auth);
  });

  test('details carry the issuer, the validity and the serial', () async {
    final info = await platform.readCertificateDetails(
      can: '123456',
      pin: 'pin',
    );

    expect(info.subjectSerialNumber, '12345678Z');
    expect(info.issuerCommonName, 'AC DNIE 004');
    expect(info.issuerOrganization, 'DIRECCION GENERAL DE LA POLICIA');
    expect(info.serialNumber, 'abc12');
    expect(info.isCurrentlyValid, isTrue);
    expect(info.notValidAfter.isAfter(info.notValidBefore), isTrue);
  });

  test('both read the requested certificate once', () async {
    await platform.readPersonalData(
      can: '123456',
      pin: 'pin',
      timeout: const Duration(seconds: 9),
      certificateType: DnieCertificateType.auth,
    );
    await platform.readCertificateDetails(can: '654321', pin: 'other');

    expect(api.calls, ['123456 pin 9 AUTH', '654321 other 30 SIGN']);
  });

  test('a certificate that cannot be read is a DnieError', () {
    platform.api = CertificateApi('not a certificate');

    expect(
      platform.readPersonalData(can: '123456', pin: 'pin'),
      throwsA(isA<DnieUnknownError>()),
    );
  });

  test('a native failure keeps its own error', () {
    platform.api = CertificateApi('')
      ..error = PlatformException(code: 'DSDNIeWrongCANException');

    expect(
      platform.readCertificateDetails(can: '123456', pin: 'pin'),
      throwsA(isA<DnieWrongCanError>()),
    );
  });
}
