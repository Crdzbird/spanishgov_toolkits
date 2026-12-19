import 'dart:typed_data';

import 'package:felectronic_dnie/felectronic_dnie.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

const _promptly = Timeout(Duration(seconds: 10));

/// Runs the native plugin on an emulator or simulator, which have no NFC.
///
/// Every operation has to reach Dart as a [DnieNfcUnavailableError], rather
/// than wait for a card that cannot come.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final session = DnieSession(can: '123456', pin: 'password1');
  final operations = <String, Future<Object?> Function()>{
    'probeCard': probeCard,
    'verifyPin': session.verifyCredentials,
    'sign': () => session.sign(Uint8List(1)),
    'readCertificate': session.readCertificate,
    'readPersonalData': session.personalData,
    'readFullIdentity': session.readFullIdentity,
  };

  test('reports that there is no NFC', () async {
    expect((await checkNfcAvailability()).isAvailable, isFalse);
  }, timeout: _promptly);

  for (final MapEntry(key: name, value: run) in operations.entries) {
    test('$name fails at once', () {
      return expectLater(run(), throwsA(isA<DnieNfcUnavailableError>()));
    }, timeout: _promptly);
  }

  test('checkReadiness captures it instead of throwing', () async {
    final readiness = await session.checkReadiness();
    expect(readiness.isReady, isFalse);
    expect(readiness.isPinCorrect, isFalse);
  }, timeout: _promptly);

  test('stopping with nothing running does nothing', () async {
    await session.stop();
  }, timeout: _promptly);
}
