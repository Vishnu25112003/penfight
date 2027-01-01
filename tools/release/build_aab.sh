#!/bin/bash
# Builds the signed Google Play bundle (game/builds/pen_fighters.aab) from the
# "Android release" export preset. The release key never goes in the project or in Git:
# give its place and passwords in the environment, for example from a password manager:
#   GODOT_ANDROID_KEYSTORE_RELEASE_PATH=/safe/place/pen_fighters_release.keystore
#   GODOT_ANDROID_KEYSTORE_RELEASE_USER=<key alias>
#   GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=<password>
# The first build downloads Gradle and the Android libraries (a few hundred MB, once).
set -euo pipefail
cd "$(dirname "$0")/../../game"
for v in GODOT_ANDROID_KEYSTORE_RELEASE_PATH GODOT_ANDROID_KEYSTORE_RELEASE_USER GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD; do
	if [ -z "${!v:-}" ]; then echo "Set $v first (see the top of this script)."; exit 1; fi
done
if [ ! -f "$GODOT_ANDROID_KEYSTORE_RELEASE_PATH" ]; then echo "No key at $GODOT_ANDROID_KEYSTORE_RELEASE_PATH"; exit 1; fi
mkdir -p builds
if grep -q "(support address)" legal/privacy.txt legal/terms.txt; then
	echo "NOTE: privacy and terms still need the support e-mail and date, so this build hides them. Do not publish it."
fi
ARGS=(--headless --export-release "Android release" builds/pen_fighters.aab)
# The Android build template (game/android/) is made from Godot's on the first build.
[ -d android/build ] || ARGS=(--install-android-build-template "${ARGS[@]}")
"${GODOT:-godot}" "${ARGS[@]}"
ls -l builds/pen_fighters.aab
