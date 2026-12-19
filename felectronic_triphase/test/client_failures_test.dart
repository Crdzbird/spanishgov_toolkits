import 'package:felectronic_triphase/felectronic_triphase.dart';
import 'package:test/test.dart';

import 'helpers/socket_exception_stub.dart';

void main() {
  TriphaseExchange exchange(TriphaseTransport transport) => TriphaseExchange(
    transport: transport,
    url: TriphaseClient.defaultServiceUrl,
    fields: 'cop=sign',
  );

  group('client', () {
    test('an HTTP failure is distinguishable, with the body kept', () async {
      Future<TriphaseResponse> transport(TriphaseRequest request) async =>
          const TriphaseResponse(statusCode: 500, body: 'boom');

      await expectLater(
        exchange(transport).preSign(),
        throwsA(
          isA<TriphaseServiceException>()
              .having((e) => e.statusCode, 'statusCode', 500)
              .having((e) => e.body, 'body', 'boom'),
        ),
      );
    });

    /// The service reports its own errors with a 200 and an ERR- body, which
    /// a status check alone would let through as success.
    test('an ERR- body is a failure even with HTTP 200', () async {
      Future<TriphaseResponse> transport(TriphaseRequest request) async =>
          const TriphaseResponse(statusCode: 200, body: 'ERR-06: bad document');

      await expectLater(
        exchange(transport).preSign(),
        throwsA(isA<TriphaseServiceException>()),
      );
    });

    test('a transport error is reported as one', () async {
      Future<TriphaseResponse> transport(TriphaseRequest request) async =>
          throw const SocketExceptionStub();

      await expectLater(
        exchange(transport).preSign(),
        throwsA(isA<TriphaseTransportException>()),
      );
    });

    test('an empty body is a failure, not an empty signature', () async {
      Future<TriphaseResponse> transport(TriphaseRequest request) async =>
          const TriphaseResponse(statusCode: 200, body: '');

      await expectLater(
        exchange(transport).preSign(),
        throwsA(isA<TriphaseProtocolException>()),
      );
    });
  });
}
