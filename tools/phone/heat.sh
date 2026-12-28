#!/bin/bash
# Heat check: plays for MINUTES (default 20) with a soft flick every few seconds and logs,
# once a minute, Android's thermal status (0 = none; 1+ = warnings), the chip and skin
# temperatures and the game's last PERF line. Output also goes to /tmp/heat.log.
. "$(dirname "$0")/common.sh"
find_phone
MIN=${1:-20}
start_game
sleep 8; adb shell input tap 540 1400; sleep 4
END=$(( $(date +%s) + MIN * 60 )); NEXT=0; i=0
: > /tmp/heat.log
while [ "$(date +%s)" -lt "$END" ]; do
	# Alternate soft flicks and stronger ones off the side; tap where Rematch sits after a match.
	if [ $((i % 4)) -eq 3 ]; then adb shell input swipe 540 1400 120 1420 700
	else adb shell input swipe 540 1400 540 1520 450; fi
	sleep 5
	[ $((i % 12)) -eq 11 ] && adb shell input tap 540 2220
	i=$((i + 1))
	if [ "$(date +%s)" -ge "$NEXT" ]; then
		NEXT=$(( $(date +%s) + 60 ))
		TH=$(adb shell dumpsys thermalservice | awk '/Thermal Status:/ {print $3; exit}')
		AP=$(adb shell dumpsys thermalservice | grep -m1 'mName=AP' | sed 's/.*mValue=\([0-9.]*\).*/\1/')
		SK=$(adb shell dumpsys thermalservice | grep -m1 'mName=SKIN' | sed 's/.*mValue=\([0-9.]*\).*/\1/')
		PERF=$(adb logcat -d -s godot:V | grep PERF | tail -1 | sed 's/.*PERF //')
		echo "$(date +%H:%M:%S) thermal=$TH ap=$AP skin=$SK $PERF" | tee -a /tmp/heat.log
	fi
done
