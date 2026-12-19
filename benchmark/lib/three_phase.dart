import 'dart:convert';
import 'dart:typed_data';

import 'package:felectronic_triphase/felectronic_triphase.dart';

/// The median time, in microseconds, to sign a document of [size] bytes with a
/// service and a key that answer at once.
Future<String> measureThreePhase(int size) async {
  final document = Uint8List.fromList([
    for (var i = 0; i < size; i++) i * 31 & 0xFF,
  ]);
  final times = <int>[];
  for (var i = 0; i < 60; i++) {
    final watch = Stopwatch()..start();
    await TriphaseClient(transport: _service()).sign(
      document: document,
      certificateBase64: 'Q2VydA==',
      format: SignatureFormat.cades,
      algorithm: SignatureAlgorithm.sha256withRsa,
      signPkcs1: (payload) async => payload,
    );
    times.add(watch.elapsedMicroseconds);
  }
  final settled = times.sublist(20)..sort();
  return '${settled[settled.length ~/ 2]}';
}

TriphaseTransport _service() {
  const session = '<xml><param n="PRE">AQID</param></xml>';
  final answers = [base64Url.encode(utf8.encode(session)), 'OK NEWID=AQID'];
  var call = 0;
  return (_) async => TriphaseResponse(statusCode: 200, body: answers[call++]);
}
