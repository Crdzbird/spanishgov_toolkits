import 'dart:io';

/// How long [work] takes, in microseconds: the median, and the 95th
/// percentile of batches long enough for the clock to measure.
({double median, double p95}) measure(Object? Function() work) {
  final warmUp = Stopwatch()..start();
  var calls = 0;
  Object? last;
  while (warmUp.elapsedMilliseconds < 1000) {
    last = work();
    calls++;
  }
  final batch = (calls ~/ 1000).clamp(1, 100000);
  final samples = <double>[for (var i = 0; i < 200; i++) _time(work, batch)]
    ..sort();
  if (identical(last, samples)) stdout.write('');
  return (median: samples[100], p95: samples[190]);
}

double _time(Object? Function() work, int batch) {
  final watch = Stopwatch()..start();
  for (var i = 0; i < batch; i++) {
    _sink = work();
  }
  return watch.elapsedMicroseconds / batch;
}

/// Keeps the compiler from leaving out work whose result nobody reads.
Object? get sink => _sink;
Object? _sink;

/// The test certificates, by name.
Map<String, File> certificates() => {
  for (final file in Directory('certificates').listSync().whereType<File>())
    file.uri.pathSegments.last.replaceAll('.der', ''): file,
};
