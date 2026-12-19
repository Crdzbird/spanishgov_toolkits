#!/bin/sh
# Runs every benchmark, compiled ahead of time, and prints the tables of the
# README. The versions take turns, so that whatever else the computer is doing
# affects them alike, and the median of the rounds is kept.
set -e
cd "$(dirname "$0")"
rounds=${1:-7}
rm -rf build results
mkdir -p build results

compile() {
  dart pub get > /dev/null
  for benchmark in versions libraries; do
    dart compile exe "bin/$benchmark.dart" -o "build/$benchmark-$1" > /dev/null
  done
}

rm -f pubspec_overrides.yaml
compile published

cat > pubspec_overrides.yaml <<'OVERRIDES'
dependency_overrides:
  felectronic_triphase:
    path: ../felectronic_triphase
  felectronic_x509:
    path: ../felectronic_x509
OVERRIDES
compile current

round=1
while [ "$round" -le "$rounds" ]; do
  ./build/versions-published >> results/published.csv
  ./build/versions-current >> results/current.csv
  ./build/libraries-current >> results/libraries.csv
  round=$((round + 1))
done
rm -f pubspec_overrides.yaml

dart pub get > /dev/null
dart run bin/summary.dart
