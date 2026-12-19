#!/bin/bash
# Runs the end-to-end tests on an iOS simulator, and once more if none starts.
#
# Flutter waits without a limit for the app to start on the simulator, and now
# and then it never does. Only that is tried again: once a test has started,
# the result of the run stands.
#
# usage, from the directory of the example: ios_end_to_end.sh <simulator id>
set -u

device=$1
start_limit=${START_LIMIT:-300}
work=$(mktemp -d)
never_started=124

has_started() {
  grep '"type":"testStart"' "$work/events" 2> /dev/null \
    | grep -qv '"name":"loading '
}

stop_run() {
  pkill -P "$1"
  kill "$1"
  sleep 5
  kill -9 "$1"
} 2> /dev/null

run_tests() {
  local run printer waited=0
  : > "$work/events"
  : > "$work/output"
  flutter test integration_test/all_tests.dart -d "$device" \
    --file-reporter "json:$work/events" > "$work/output" 2>&1 &
  run=$!
  tail -f "$work/output" &
  printer=$!

  while kill -0 "$run" 2> /dev/null && ! has_started; do
    sleep 5
    if grep -q "Xcode build done" "$work/output"; then
      waited=$((waited + 5))
    fi
    if [ "$waited" -ge "$start_limit" ] && ! has_started; then
      stop_run "$run"
      kill "$printer"
      return "$never_started"
    fi
  done

  wait "$run"
  local result=$?
  sleep 1
  kill "$printer"
  return "$result"
}

boot() {
  xcrun simctl boot "$device" 2> /dev/null
  xcrun simctl bootstatus "$device"
}

boot
run_tests
result=$?
if [ "$result" -eq "$never_started" ]; then
  echo "::warning::No test started in $start_limit seconds. Trying once more."
  xcrun simctl shutdown "$device"
  boot
  run_tests
  result=$?
fi
if [ "$result" -eq "$never_started" ]; then
  echo "::error::No test started in $start_limit seconds, twice."
fi
exit "$result"
