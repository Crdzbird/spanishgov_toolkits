import 'package:felectronic_benchmark/measure.dart';
import 'package:felectronic_benchmark/parsers.dart';
import 'package:felectronic_x509/felectronic_x509.dart';

/// Compares parsing a certificate with other libraries.
///
/// A library that gets a field wrong is reported, and not timed.
void main() {
  for (final MapEntry(key: certificate, value: file)
      in certificates().entries) {
    final der = file.readAsBytesSync();
    final pem = X509Parser.fromDer(der).pem;
    final expected = parsers['felectronic_x509']!(der, pem);
    for (final MapEntry(key: library, value: parse) in parsers.entries) {
      final problem = _problem(() => parse(der, pem), expected);
      if (problem != null) {
        print('$certificate,$library,,,$problem');
        continue;
      }
      final time = measure(() => parse(der, pem));
      print(
        '$certificate,$library,${time.median.toStringAsFixed(2)},'
        '${time.p95.toStringAsFixed(2)},',
      );
    }
  }
}

String? _problem(Fields Function() parse, Fields expected) {
  try {
    final actual = parse();
    if (actual.name != expected.name) return 'name: ${actual.name}';
    final isSame = actual.expiry.isAtSameMomentAs(expected.expiry);
    return isSame ? null : 'expiry: ${actual.expiry}';
  } on Object catch (error) {
    return '$error'.split('\n').first.replaceAll(',', ';');
  }
}
