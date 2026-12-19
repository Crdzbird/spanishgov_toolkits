import 'package:felectronic_clave/felectronic_clave.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'helpers/clave_fixtures.dart';
import 'helpers/memory_storage.dart';

const _session = ClaveMobileSession(
  token: 't',
  verificationCode: '1',
  document: 'd',
);

void main() {
  late int calls;
  late Map<String, String> stored;

  ClaveRepository answering(Future<http.Response> Function(int call) answer) {
    calls = 0;
    stored = {};
    return ClaveRepository(
      testConfig,
      storage: MemoryStorage(stored),
      httpClient: ClaveHttpClient(MockClient((_) => answer(++calls))),
    );
  }

  Stream<ClavePollStatus> poll(ClaveRepository repository) =>
      ClaveMobilePoller(repository).poll(
        session: _session,
        initialDelay: const Duration(milliseconds: 5),
        interval: const Duration(milliseconds: 5),
      );

  test('an answer with no session token is an error', () {
    final repository = answering((_) async => http.Response('{}', 200));
    expect(
      repository.sendNotificationCode(document: 'd', contrast: 'c'),
      throwsA(isA<ClaveUnknownError>()),
    );
  });

  test('polling goes on after losing the connection', () async {
    final repository = answering((call) async {
      if (call < 3) throw http.ClientException('offline');
      return http.Response('{"access_token":"a"}', 200);
    });
    final statuses = await poll(repository).toList();
    expect(statuses, [
      isA<ClavePollWaiting>(),
      isA<ClavePollWaiting>(),
      isA<ClavePollSuccess>(),
    ]);
    expect(stored['access_token'], 'a');
  });

  test('no request is sent once the listener has left', () async {
    final repository = answering((_) async => http.Response('', 403));
    final statuses = <ClavePollStatus>[];
    final subscription = poll(repository).listen(statuses.add);
    await subscription.cancel();
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(calls, 0);
    expect(statuses, isEmpty);
  });
}
