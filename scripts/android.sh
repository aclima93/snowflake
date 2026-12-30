#!/bin/bash
# Builds the Android app and opens it on a phone or emulator
#
# Usage: bash scripts/android.sh [--build-only] [emulator name]
#
# Without a name it uses the phone or emulator that is already connected, or else starts the first emulator.
# To choose between several that are connected, set ANDROID_SERIAL to one of those in: adb devices

set -euo pipefail
source "$(dirname "$0")/common.sh"

build_only=
name=
for argument in "$@"; do
    case "$argument" in
        --build-only) build_only=1 ;;
        -*) usage; exit 1 ;;
        *) [ -z "$name" ] || { usage; exit 1; }; name=$argument ;;
    esac
done

need_java
find_android_sdk
adb=$ANDROID_HOME/platform-tools/adb
emulator=$ANDROID_HOME/emulator/emulator

echo "Building the Android app..."
./gradlew --quiet :app:assembleDebug
app=app/build/outputs/apk/debug/app-universal-debug.apk
echo "Built $app"
[ -n "$build_only" ] && exit

devices() {
    "$adb" devices | awk '$2 == "device" { print $1 }'
}

if [ -n "$name" ]; then
    # The serial number of the emulator with this name, if it is already on
    for serial in $(devices | grep '^emulator-' || true); do
        if [ "$("$adb" -s "$serial" emu avd name | head -1 | tr -d '\r')" = "$name" ]; then
            export ANDROID_SERIAL=$serial
        fi
    done
fi

if [ -n "$name" ] && [ -z "${ANDROID_SERIAL:-}" ] || [ -z "$(devices)" ]; then
    [ -x "$emulator" ] || fail "No phone is connected, and the Android emulator is missing"
    [ -n "$name" ] || name=$("$emulator" -list-avds | grep -v '^INFO' | head -1)
    [ -n "$name" ] || fail "No phone is connected, and there is no emulator. Create one in Android Studio"
    port=5554
    while devices | grep -q "^emulator-$port$"; do port=$((port + 2)); done
    export ANDROID_SERIAL=emulator-$port
    echo "Starting the emulator $name..."
    nohup "$emulator" -avd "$name" -port "$port" >/dev/null 2>&1 &
    "$adb" wait-for-device
    until [ "$("$adb" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; do sleep 1; done
elif [ -z "${ANDROID_SERIAL:-}" ] && [ "$(devices | wc -l)" -gt 1 ]; then
    "$adb" devices
    fail "Several devices are connected. Choose one with ANDROID_SERIAL"
fi

"$adb" install -r "$app" >/dev/null
# The panic button changes which screen opens the app, so ask Android
screen=$("$adb" shell cmd package resolve-activity --brief io.bloco.snowflake.debug | tail -1 | tr -d '\r')
"$adb" shell am start -n "$screen" >/dev/null
echo "Opened Snowflake Debug"
