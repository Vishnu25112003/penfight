# Shared settings for the phone scripts. Source it: . "$(dirname "$0")/common.sh"
# The phone's wireless-debugging port changes when debugging restarts; set PHONE to the
# address `adb mdns services` shows (_adb-tls-connect), or let find_phone look it up.
# Set ADB_BIN or GODOT to use another copy. Windows (Git Bash) keeps the SDK in %APPDATA%.
if [ -z "$ADB_BIN" ]; then
	ADB_BIN=~/.local/share/godot/android-sdk/platform-tools/adb
	[ -n "$APPDATA" ] && ADB_BIN="$(cygpath "$APPDATA")/Godot/android-sdk/platform-tools/adb.exe"
fi
GODOT="${GODOT:-godot}"
PKG="${PKG:-com.penfighters.dev}"
GAME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../game" && pwd)"
find_phone() {
	# A phone already connected by address comes first; mdns can list stale ports.
	# (adb may list it by address or by its network service name).
	[ -z "$PHONE" ] && PHONE=$("$ADB_BIN" devices | tr -d '\r' | awk -F'\t' 'NR > 1 && $2 == "device" {print $1; exit}')
	if [ -z "$PHONE" ]; then
		for p in $("$ADB_BIN" mdns services | tr -d '\r' | awk '/_adb-tls-connect/ {print $NF}'); do
			timeout 10 "$ADB_BIN" connect "$p" | grep -q "connected" && { PHONE=$p; break; }
		done
	fi
	[ -n "$PHONE" ] || { echo "phone not found: turn on wireless debugging" >&2; exit 1; }
	"$ADB_BIN" devices | tr -d '\r' | grep -qF "$PHONE" || timeout 20 "$ADB_BIN" connect "$PHONE" >/dev/null
	"$ADB_BIN" -s "$PHONE" get-state >/dev/null 2>&1 || { echo "cannot connect to $PHONE" >&2; exit 1; }
}
adb() { "$ADB_BIN" -s "$PHONE" "$@"; }
start_game() {
	adb shell input keyevent KEYCODE_WAKEUP
	adb shell am force-stop $PKG
	adb shell am start -n $PKG/com.godot.game.GodotAppLauncher >/dev/null
}
