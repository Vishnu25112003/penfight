#!/usr/bin/env bash
# Runs every automatic test. Exit 0 = all passed.
#   game/tests/run_tests.sh            import, then every test suite (about 1 minute)
#   game/tests/run_tests.sh --stress   also the 1,000-shot physics test (a few minutes more)
# Set GODOT to use another Godot binary (default: godot on the PATH).
# Fails on a failed check, and also on any script error in the log, because Godot
# can print a script error and still exit 0.
set -uo pipefail

GAME="$(cd "$(dirname "$0")/.." && pwd)"
GODOT="${GODOT:-godot}"
LOGS="$(mktemp -d)"
STATUS=0

# Error lines that a test causes on purpose.
EXPECTED='App: no screen at res://screens/no_such_screen.tscn
Cannot open file '"'"'res://no_such_scene_for_loading_test.tscn'"'"'.
Failed loading resource: res://no_such_scene_for_loading_test.tscn.'

scan() {  # scan LOG NAME: fail on error lines that are not expected
	local bad
	bad="$(grep -E '^[[:space:]]*(SCRIPT ERROR|ERROR|Parse Error):' "$1" | grep -vF "$EXPECTED")"
	if [ -n "$bad" ]; then
		echo "$2: errors in the log:"
		echo "$bad" | head -20
		STATUS=1
	fi
}

echo "Importing..."
timeout 600 "$GODOT" --headless --path "$GAME" --import > "$LOGS/import.log" 2>&1
scan "$LOGS/import.log" import

echo "Running tests..."
timeout 900 "$GODOT" --headless --path "$GAME" --fixed-fps 240 --script res://tests/test_runner.gd > "$LOGS/tests.log" 2>&1
code=$?
grep -E 'FAIL' "$LOGS/tests.log" | head -20
grep -E '^Results:' "$LOGS/tests.log" || { echo "tests: no Results line (crashed or timed out?)"; STATUS=1; }
[ $code -eq 0 ] || STATUS=1
grep -Eq '^Results: [1-9][0-9]* passed, 0 failed' "$LOGS/tests.log" || STATUS=1
scan "$LOGS/tests.log" tests

if [ "${1:-}" = "--stress" ]; then
	echo "Running 1,000 shots..."
	timeout 1800 "$GODOT" --headless --path "$GAME" --fixed-fps 240 --script res://tests/pen_stress.gd -- 1000 > "$LOGS/stress.log" 2>&1
	code=$?
	grep -E '^Shots:' "$LOGS/stress.log" || { echo "stress: no Shots line (crashed or timed out?)"; STATUS=1; }
	[ $code -eq 0 ] || STATUS=1
	scan "$LOGS/stress.log" stress
fi

if [ $STATUS -eq 0 ]; then
	echo "ALL PASSED"
	rm -rf "$LOGS"
else
	echo "FAILED (logs in $LOGS)"
fi
exit $STATUS
