import 'dart:convert';
import 'dart:typed_data';

import 'package:felectronic_benchmark/measure.dart';
import 'package:felectronic_benchmark/three_phase.dart';
import 'package:felectronic_x509/felectronic_x509.dart';

/// Measures the felectronic packages that `dart pub get` resolved.
///
/// `run.sh` runs it twice, with the published versions and with this checkout.
Future<void> main() async {
  for (final MapEntry(key: name, value: file) in certificates().entries) {
    final der = file.readAsBytesSync();
    final pem = X509Parser.fromDer(der).pem;
    _report('parse $name', () => X509Parser.fromDer(der));
    _report('parse $name from PEM', () => X509Parser.fromPem(pem));
  }
  final rich = certificates()['all_extensions_rsa_4096']!.readAsBytesSync();
  _report('read every extension', () {
    final c = X509Parser.fromDer(rich);
    return [
      c.keyUsage,
      c.extendedKeyUsage,
      c.subjectAltNames,
      c.crlDistributionPoints,
      c.ocspUrls,
      c.caIssuerUrls,
      c.certificatePolicies,
      c.authorityKeyIdentifier,
      c.subjectKeyIdentifier,
    ];
  });
  for (final size in [1024, 100 * 1024, 5 * 1024 * 1024]) {
    final time = await measureThreePhase(size);
    print('three-phase requests for ${size ~/ 1024} KB,$time');
  }
  final integer = _integer(64 * 1024);
  final watch = Stopwatch()..start();
  Asn1Reader(integer).readInteger();
  print('read a hostile 64 KB integer,${watch.elapsedMicroseconds}');
}

void _report(String name, Object? Function() work) =>
    print('$name,${measure(work).median.toStringAsFixed(2)}');

Uint8List _integer(int length) => Uint8List.fromList([
  2,
  0x83,
  length >> 16,
  length >> 8 & 0xFF,
  length & 0xFF,
  ...utf8.encode('Z' * length),
]);
