import 'dart:typed_data';

import 'package:felectronic_dnie/felectronic_dnie.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/dnie_certificate.dart';
import 'helpers/mock_platform.dart';

void main() {
  late MockFelectronicDniePlatform platform;

  setUp(() => platform = installMockPlatform());

  Future<SignedData> read() => platform.readCertificate(
    can: any(named: 'can'),
    pin: any(named: 'pin'),
    timeout: any(named: 'timeout'),
    certificateType: any(named: 'certificateType'),
  );

  void answerWith(String certificate) => when(read).thenAnswer(
    (_) async => SignedData(
      signedData: Uint8List(0),
      signedDataBase64: '',
      certificate: certificate,
    ),
  );

  test('readFullIdentity reads the card once', () async {
    answerWith(dnieCertificate);

    final identity = await DnieSession(
      can: '123456',
      pin: 'password1',
    ).readFullIdentity();

    expect(identity.fullName, 'MARIA JOSE MUÑOZ GARCIA');
    expect(identity.nif, '12345678Z');
    expect(identity.certificateInfo.issuerCommonName, 'AC DNIE 004');
    verify(read).called(1);
    verifyNoMoreInteractions(platform);
  });

  test('a certificate that cannot be decoded is a DnieError', () {
    answerWith('');

    expect(
      readFullIdentity(can: '123456', pin: 'password1'),
      throwsA(isA<DnieUnknownError>()),
    );
  });
}
