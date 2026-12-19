import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/certificate_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('$MethodChannelFelectronicCertificates', () {
    late MethodChannelFelectronicCertificates platform;
    late _MockHostApi mockApi;

    setUp(() {
      platform = MethodChannelFelectronicCertificates();
      mockApi = _MockHostApi();
      platform.api = mockApi;
    });

    test('getAllCertificates returns list of DeviceCertificate', () async {
      mockApi.allCertificatesResult = [
        DeviceCertificateMessage(
          serialNumber: 'abc123',
          encoded: expiredCertDer,
        ),
      ];

      final result = await platform.getAllCertificates();
      expect(result, hasLength(1));
      expect(result.first.serialNumber, 'abc123');
      // Names, expiry and usages all come out of the DER now.
      expect(result.first.holderName, 'CADUCADO - GARCIA GARCIA, JUAN');
      expect(result.first.expirationDate, DateTime.utc(2021));
      expect(result.first.usages, [
        CertKeyUsage.authentication,
        CertKeyUsage.signing,
      ]);
    });

    test('getAllCertificates filters out null entries', () async {
      mockApi.allCertificatesResult = [
        DeviceCertificateMessage(
          serialNumber: 'abc123',
          encoded: signingCertDer,
        ),
        null,
      ];

      final result = await platform.getAllCertificates();
      expect(result, hasLength(1));
    });

    test('getDefaultCertificate returns certificate', () async {
      mockApi.defaultCertificateResult = DeviceCertificateMessage(
        serialNumber: 'def456',
        alias: 'My Cert',
        encoded: authCertDer,
      );

      final result = await platform.getDefaultCertificate();
      expect(result, isNotNull);
      expect(result!.serialNumber, 'def456');
      expect(result.alias, 'My Cert');
      expect(result.usages, [CertKeyUsage.authentication]);
    });

    test('getDefaultCertificate returns null when none selected', () async {
      mockApi.defaultCertificateResult = null;

      final result = await platform.getDefaultCertificate();
      expect(result, isNull);
    });

    test('selectDefaultCertificate returns certificate', () async {
      mockApi.selectCertificateResult = DeviceCertificateMessage(
        serialNumber: 'ghi789',
        encoded: encryptionCertDer,
      );

      final result = await platform.selectDefaultCertificate();
      expect(result, isNotNull);
      expect(result!.usages, [CertKeyUsage.encryption]);
    });

    test('setDefaultCertificateBySerialNumber passes serial', () async {
      await platform.setDefaultCertificateBySerialNumber('abc123');
      expect(mockApi.lastSetSerial, 'abc123');
    });

    test('clearDefaultCertificate completes', () async {
      await platform.clearDefaultCertificate();
      expect(mockApi.clearDefaultCalled, isTrue);
    });

    test('signWithDefaultCertificate passes correct algorithm', () async {
      mockApi.signResult = Uint8List.fromList([10, 20, 30]);

      final result = await platform.signWithDefaultCertificate(
        Uint8List.fromList([42]),
      );
      expect(result, Uint8List.fromList([10, 20, 30]));
      expect(mockApi.lastSignAlgorithm, CertSignAlgorithmMessage.sha256rsa);
    });

    test('signWithCertificate names the certificate canonically', () async {
      mockApi.signResult = Uint8List.fromList([7]);

      final result = await platform.signWithCertificate(
        '00:AB:12',
        Uint8List.fromList([42]),
      );

      expect(result, [7]);
      expect(mockApi.lastSignSerial, 'ab12');
    });

    test('signWithDefaultCertificate passes SHA512EC', () async {
      mockApi.signResult = Uint8List.fromList([10, 20, 30]);

      await platform.signWithDefaultCertificate(
        Uint8List.fromList([42]),
        algorithm: CertSignAlgorithm.sha512ec,
      );
      expect(mockApi.lastSignAlgorithm, CertSignAlgorithmMessage.sha512ec);
    });

    test('signWithDefaultCertificate throws CertSigningError', () async {
      mockApi.signError = PlatformException(
        code: 'SigningError',
        message: 'Failed',
      );

      expect(
        () => platform.signWithDefaultCertificate(Uint8List(1)),
        throwsA(isA<CertSigningError>()),
      );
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

class _MockHostApi implements FelectronicCertificatesHostApi {
  String? lastSignSerial;
  List<DeviceCertificateMessage?>? allCertificatesResult;
  DeviceCertificateMessage? defaultCertificateResult;
  DeviceCertificateMessage? selectCertificateResult;
  Uint8List? signResult;
  PlatformException? signError;
  PlatformException? importError;

  String? lastSetSerial;
  bool clearDefaultCalled = false;
  CertSignAlgorithmMessage? lastSignAlgorithm;
  String? lastImportPassword;
  String? lastImportAlias;
  bool deleteDefaultCalled = false;
  String? lastDeleteSerial;

  @override
  // ignore: non_constant_identifier_names, Pigeon-generated field name.
  BinaryMessenger? get pigeonVar_binaryMessenger => null;

  @override
  // ignore: non_constant_identifier_names, Pigeon-generated field name.
  String get pigeonVar_messageChannelSuffix => '';

  @override
  Future<List<DeviceCertificateMessage?>> getAllCertificates() async =>
      allCertificatesResult ?? [];

  @override
  Future<DeviceCertificateMessage?> getDefaultCertificate() async =>
      defaultCertificateResult;

  @override
  Future<DeviceCertificateMessage?> selectDefaultCertificate() async =>
      selectCertificateResult;

  @override
  Future<void> setDefaultCertificateBySerialNumber(String serialNumber) async {
    lastSetSerial = serialNumber;
  }

  @override
  Future<void> clearDefaultCertificate() async {
    clearDefaultCalled = true;
  }

  @override
  Future<Uint8List> signWithCertificate(
    String serialNumber,
    Uint8List data,
    CertSignAlgorithmMessage algorithm,
  ) {
    lastSignSerial = serialNumber;
    return signWithDefaultCertificate(data, algorithm);
  }

  @override
  Future<Uint8List> signWithDefaultCertificate(
    Uint8List data,
    CertSignAlgorithmMessage algorithm,
  ) async {
    lastSignAlgorithm = algorithm;
    if (signError != null) throw signError!;
    return signResult!;
  }

  @override
  Future<void> importCertificate(
    Uint8List pkcs12Data,
    String? password,
    String? alias,
  ) async {
    lastImportPassword = password;
    lastImportAlias = alias;
    if (importError != null) throw importError!;
  }

  @override
  Future<void> deleteDefaultCertificate() async {
    deleteDefaultCalled = true;
  }

  @override
  Future<void> deleteCertificateBySerialNumber(String serialNumber) async {
    lastDeleteSerial = serialNumber;
  }
}
