#!/bin/bash
# Generates the Xcode project, then builds the iOS app and opens it in a simulator
#
# Usage: bash scripts/ios.sh [--build-only] [simulator name]
#
# Without a name it uses a simulator that is already on, or else the newest iPhone Pro.
# Example: bash scripts/ios.sh "iPad Pro 11-inch (M5)"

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

find_xcode
# Prints the identifier and the name of the simulator, from the newest iOS that has it
simulator=$(xcrun simctl list devices available --json | python3 -c '
import json, re, sys
name = sys.argv[1]
found = []
for runtime, devices in json.load(sys.stdin)["devices"].items():
    version = re.search(r"SimRuntime\.iOS-([\d-]+)$", runtime)
    if not version:
        continue
    version = [int(number) for number in version[1].split("-")]
    if version < [18]:
        continue
    for device in devices:
        booted = device["state"] == "Booted"
        if device["name"] == name if name else booted or re.fullmatch(r"iPhone \d+ Pro", device["name"]):
            found.append((booted, version, device["name"], device["udid"]))
if found:
    best = max(found)
    print(best[3], best[2])
' "$name")
[ -n "$simulator" ] || fail "No simulator ${name:+called \"$name\" }with iOS 18 or later. See them with: xcrun simctl list devices"
id=${simulator%% *}
echo "Using the simulator ${simulator#* }"

build_apple_app Snowflake "platform=iOS Simulator,id=$id"
app=iosApp/build/Build/Products/Debug-iphonesimulator/Snowflake.app
echo "Built $app"
[ -n "$build_only" ] && exit

xcrun simctl bootstatus "$id" -b >/dev/null
open -a "$(xcode-select -p)/Applications/Simulator.app"
xcrun simctl install "$id" "$app"
xcrun simctl launch --terminate-running-process "$id" io.github.aclima93.snowflake >/dev/null
echo "Opened Snowflake in the simulator"
