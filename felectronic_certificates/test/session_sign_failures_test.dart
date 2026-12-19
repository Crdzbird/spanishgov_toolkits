import 'dart:typed_data';

import 'package:felectronic_certificates/felectronic_certificates.dart';
import 'package:felectronic_certificates_platform_interface/felectronic_certificates_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/signing_platform.dart';

void main() {
  group('CertificateSession.sign', () {
    late SigningPlatform platform;

    setUp(() {
      platform = SigningPlatform();
      FelectronicCertificatesPlatform.instance = platform;
    });

    Future<CertificateSession> session() async =>
        (await CertificateSession.fromDefault())!;

    /// This package performs no network I/O of its own, so asking for a format
    /// without a transport is a programming error, caught immediately.
    test('a format without a transport is rejected', () async {
      final active = await session();
      expect(
        () =>
            active.sign(Uint8List.fromList([1]), format: SignatureFormat.pades),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('a service failure surfaces as a typed exception', () async {
      Future<TriphaseResponse> transport(TriphaseRequest request) async =>
          const TriphaseResponse(statusCode: 503, body: 'unavailable');

      await expectLater(
        (await session()).sign(
          Uint8List.fromList([1]),
          format: SignatureFormat.pades,
          transport: transport,
        ),
        throwsA(isA<TriphaseServiceException>()),
      );
    });
  });
}
