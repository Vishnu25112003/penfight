#!/bin/bash
# Export the debug APK, install it, start it and take a screenshot.
# usage: tools/phone/run.sh TAG [wait_seconds]   -> /tmp/phone_TAG.png
. "$(dirname "$0")/common.sh"
find_phone
cd "$GAME_DIR"
timeout 600 "$GODOT" --headless --export-debug "Android" builds/pen_fighters_debug.apk 2>&1 | grep -E "SCRIPT ERROR|Parse Error" | head -3
timeout 240 "$ADB_BIN" -s "$PHONE" install -r builds/pen_fighters_debug.apk | tail -1
adb logcat -c
start_game
sleep "${2:-9}"
adb exec-out screencap -p > "/tmp/phone_$1.png"
adb logcat -d -s godot:V | grep -E "PERF|FIRST_FRAME|ERROR|SCRIPT" | tail -4
