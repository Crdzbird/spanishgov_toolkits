import 'dart:io';

/// Prints the results as Markdown tables, with the median of all the rounds.
void main() {
  final published = _medians('published', 1);
  final current = _medians('current', 1);
  print('| | Published | Now | |\n|---|---|---|---|');
  for (final MapEntry(key: name, value: before) in published.entries) {
    final after = current[name];
    if (before == null || after == null) continue;
    final factor = (before / after).toStringAsFixed(1);
    print('| $name | ${_time(before)} | ${_time(after)} | $factor times |');
  }

  final libraries = _medians('libraries', 2);
  final certificates = {for (final key in libraries.keys) key.split(',').first};
  final names = {for (final key in libraries.keys) key.split(',').last};
  print('\n| Library | ${certificates.join(' | ')} |');
  print('|---|${'---|' * certificates.length}');
  for (final name in names) {
    final times = certificates.map((c) => _time(libraries['$c,$name']));
    print('| $name | ${times.join(' | ')} |');
  }
}

/// The median of each benchmark in a file, whose name takes [width] columns.
Map<String, double?> _medians(String file, int width) {
  final times = <String, List<double>>{};
  for (final line in File('results/$file.csv').readAsLinesSync()) {
    final columns = line.split(',');
    times.putIfAbsent(columns.take(width).join(','), () => []).addAll([
      ?double.tryParse(columns[width]),
    ]);
  }
  return times.map((name, all) {
    all.sort();
    return MapEntry(name, all.isEmpty ? null : all[all.length ~/ 2]);
  });
}

String _time(double? microseconds) => switch (microseconds) {
  null => 'wrong result',
  < 1000 => '${microseconds.toStringAsFixed(1)} us',
  _ => '${(microseconds / 1000).toStringAsFixed(1)} ms',
};
