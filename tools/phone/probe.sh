#!/bin/bash
# Run the performance probe (game/debug/perf_probe.gd) on the installed debug build and
# print, per phase, the graphics clock, how busy the chip was, and clock x busy (million
# cycles a second; the fair measure, since the phone moves the clock to keep ~80 % busy).
# usage: tools/phone/probe.sh "all,no_room,no_3d" [seconds] [push 0|1]
# The game opens a new match first (taps "new match" if a match was saved).
. "$(dirname "$0")/common.sh"
find_phone
PHASES=${1:-all,no_room,no_3d}; SECS=${2:-5}; PUSH=${3:-0}
N=$(echo "$PHASES" | tr ',' '\n' | wc -l)
printf 'phases=%s\nseconds=%s\nstart=16\npush=%s\n' "$PHASES" "$SECS" "$PUSH" \
	| adb shell "run-as $PKG sh -c 'cat > files/probe.cfg'"
adb logcat -c
start_game
sleep 8; adb shell input tap 540 1400; sleep 6
SAMPLES=$(python3 -c "print(int(($N * 2 * $SECS + 6) / 0.3))")
adb shell "for i in \$(seq 1 $SAMPLES); do echo \"\$(date +%s.%N | cut -c1-14) \$(cat /sys/kernel/gpu/gpu_clock) \$(cat /sys/kernel/gpu/gpu_busy)\"; sleep 0.2; done" > /tmp/probe_clock.txt
adb shell "run-as $PKG rm files/probe.cfg"
adb logcat -d -v epoch -s godot:V | grep -E "PROBE|ERROR" > /tmp/probe_log.txt
grep ERROR /tmp/probe_log.txt | head -3
python3 - "$SECS" <<'PY'
import sys
secs = float(sys.argv[1])
phases = []
for line in open('/tmp/probe_log.txt'):
    f = line.split()
    if 'PROBE' in line and 'gpu=' in line:
        phases.append((float(f[0]), f[-3], f[-2], f[-1]))
clock = []
for line in open('/tmp/probe_clock.txt'):
    f = line.split()
    try:
        clock.append((float(f[0]), int(f[1]), int(f[2].rstrip('%'))))
    except (ValueError, IndexError):
        pass
for end, name, gpu, slow in phases:
    s = [(c, b) for t, c, b in clock if end - secs + 0.8 < t < end - 0.3]
    if s:
        mhz = sum(c for c, b in s) / len(s) / 1000
        busy = sum(b for c, b in s) / len(s)
        work = sum(c * b / 100 for c, b in s) / len(s) / 1000
        print(f"{name:10s} clock={mhz:4.0f} busy={busy:3.0f}% work={work:4.0f} {gpu} {slow}")
PY
