import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/recording_host_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('$MethodChannelFelectronicCertificates', () {
    late MethodChannelFelectronicCertificates platform;
    late RecordingHostApi mockApi;

    setUp(() {
      platform = MethodChannelFelectronicCertificates();
      mockApi = RecordingHostApi();
      platform.api = mockApi;
    });

    test('setDefaultCertificateBySerialNumber passes serial', () async {
      await platform.setDefaultCertificateBySerialNumber('abc123');
      expect(mockApi.lastSetSerial, 'abc123');
    });

    test('clearDefaultCertificate completes', () async {
      await platform.clearDefaultCertificate();
      expect(mockApi.clearDefaultCalled, isTrue);
    });

    test('importCertificate passes data and password', () async {
      await platform.importCertificate(
        Uint8List.fromList([1, 2]),
        password: 'secret',
        alias: 'myAlias',
      );
      expect(mockApi.lastImportPassword, 'secret');
      expect(mockApi.lastImportAlias, 'myAlias');
    });

    test('importCertificate throws CertIncorrectPasswordError', () async {
      mockApi.importError = PlatformException(
        code: 'IncorrectPassword',
        message: 'Bad password',
      );

      expect(
        () => platform.importCertificate(Uint8List(1), password: 'wrong'),
        throwsA(isA<CertIncorrectPasswordError>()),
      );
    });

    test('importCertificate throws CertAlreadyExistsError', () async {
      mockApi.importError = PlatformException(
        code: 'CertificateInKeyChain',
        message: 'Exists',
      );

      expect(
        () => platform.importCertificate(Uint8List(1)),
        throwsA(isA<CertAlreadyExistsError>()),
      );
    });

    test('deleteDefaultCertificate completes', () async {
      await platform.deleteDefaultCertificate();
      expect(mockApi.deleteDefaultCalled, isTrue);
    });

    test('deleteCertificateBySerialNumber passes serial', () async {
      await platform.deleteCertificateBySerialNumber('abc123');
      expect(mockApi.lastDeleteSerial, 'abc123');
    });
  });
}
