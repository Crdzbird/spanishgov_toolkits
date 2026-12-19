import 'package:felectronic_certificates/felectronic_certificates.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

const _alias = 'felectronic integration test';

/// Runs the native plugin against the device's real certificate store.
///
/// Android imports and chooses certificates on system screens, which a test
/// cannot drive, so there it checks the failures. iOS runs the whole cycle, and
/// only ever deletes the certificate it imported.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final data = Uint8List.fromList([1, 2, 3]);
  final onApple = defaultTargetPlatform == TargetPlatform.iOS;
  late Uint8List file;

  setUpAll(() async {
    final asset = await rootBundle.load('assets/test.p12');
    file = asset.buffer.asUint8List();
  });

  tearDown(clearDefaultCertificate);

  test('signing needs a default certificate', () {
    expect(
      signWithDefaultCertificate(data),
      throwsA(isA<CertNotSelectedError>()),
    );
  });

  test('a serial number nobody has is not found', () async {
    await expectLater(
      setDefaultCertificateBySerialNumber('deadbeef'),
      throwsA(isA<CertNotFoundError>()),
    );
    await expectLater(
      deleteCertificateBySerialNumber('deadbeef'),
      throwsA(isA<CertNotFoundError>()),
    );
  });

  test('a wrong password is reported as one', () {
    expect(
      importCertificate(file, password: 'wrong'),
      throwsA(isA<CertIncorrectPasswordError>()),
    );
  });

  test('imports, signs with and deletes a certificate', () async {
    Future<List<DeviceCertificate>> imported() async => [
      for (final certificate in await getAllCertificates())
        if (certificate.alias == _alias) certificate,
    ];
    for (final leftover in await imported()) {
      await deleteCertificateBySerialNumber(leftover.serialNumber);
    }
    await importCertificate(file, password: 'test', alias: _alias);
    final stored = (await imported()).single;
    expect(stored.signingChain, isNotEmpty);

    await setDefaultCertificateBySerialNumber(stored.serialNumber);
    final session = (await CertificateSession.fromDefault())!;
    await clearDefaultCertificate();
    expect(await session.sign(data), hasLength(greaterThanOrEqualTo(256)));

    await expectLater(
      importCertificate(file, password: 'test'),
      throwsA(isA<CertAlreadyExistsError>()),
    );
    await session.delete();
    expect(await imported(), isEmpty);
  }, skip: !onApple);
}
