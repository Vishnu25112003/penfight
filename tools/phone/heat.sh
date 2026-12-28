#!/bin/bash
# Heat check: the game plays itself (game/debug/auto_play.gd) for MINUTES (default 20) and,
# once a minute, this logs Android's thermal status (0 = none; 1+ = warnings), the chip
# and skin temperatures and the game's last PERF line. Output also goes to /tmp/heat.log.
. "$(dirname "$0")/common.sh"
find_phone
MIN=${1:-20}
# Extra autoplay settings for experiments, e.g. "ticks=120" or "scale=0.75".
EXTRA=${2:-}
printf 'every=4\n%s\n' "$(echo "$EXTRA" | tr ' ' '\n')" | adb shell "run-as $PKG sh -c 'cat > files/autoplay.cfg'"
adb logcat -c
start_game
sleep 8; adb shell input tap 540 1400
END=$(( $(date +%s) + MIN * 60 ))
: > /tmp/heat.log; : > /tmp/heat_perf.log
while [ "$(date +%s)" -lt "$END" ]; do
	sleep 60
	TS=$(adb shell dumpsys thermalservice)
	TH=$(echo "$TS" | awk '/Thermal Status:/ {print $3; exit}')
	AP=$(echo "$TS" | grep -m1 'mName=AP' | sed 's/.*mValue=\([0-9.]*\).*/\1/')
	SK=$(echo "$TS" | grep -m1 'mName=SKIN' | sed 's/.*mValue=\([0-9.]*\).*/\1/')
	LOG=$(adb logcat -d -s godot:V); adb logcat -c
	echo "$LOG" | grep PERF >> /tmp/heat_perf.log
	PERF=$(echo "$LOG" | grep PERF | tail -1 | sed 's/.*PERF //')
	AUTO=$(echo "$LOG" | grep AUTOPLAY | tail -1 | sed 's/.*AUTOPLAY //')
	FOCUS=$(adb shell dumpsys window | grep -m1 mCurrentFocus | grep -q "$PKG" && echo game || echo "OTHER APP")
	echo "$(date +%H:%M:%S) [$FOCUS] thermal=$TH ap=$AP skin=$SK | $PERF | $AUTO" | tee -a /tmp/heat.log
done
adb shell "run-as $PKG rm files/autoplay.cfg"
echo "PERF windows: $(wc -l < /tmp/heat_perf.log), fps per window:"
grep -o "fps=[0-9]*" /tmp/heat_perf.log | sort | uniq -c | sort -rn | head -5
echo "slow frames (over 25 ms) in all: $(grep -o "slow=[0-9]*" /tmp/heat_perf.log | cut -d= -f2 | awk "{s+=\$1} END {print s}")"
