#!/bin/bash
# Time from launching the installed game to its first screen being drawn, 3 cold starts.
# Reads the FIRST_FRAME line that debug builds print (game/main.gd).
. "$(dirname "$0")/common.sh"
find_phone
for i in 1 2 3; do
	adb shell am force-stop $PKG; sleep 2
	adb logcat -c
	T0=$(adb shell 'date +%s%3N')
	adb shell am start -n $PKG/com.godot.game.GodotAppLauncher >/dev/null
	sleep 10
	T1=$(adb logcat -d -v epoch -s godot:V | awk '/FIRST_FRAME/ {split($1,a,"."); print a[1] a[2]; exit}')
	[ -n "$T1" ] && echo "start $i: $((T1 - T0)) ms" || echo "start $i: no FIRST_FRAME line"
done
