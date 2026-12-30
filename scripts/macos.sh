#!/bin/bash
# Generates the Xcode project, then builds and opens the macOS app
#
# Usage: bash scripts/macos.sh [--build-only]

set -euo pipefail
source "$(dirname "$0")/common.sh"

case "${*:-}" in
    "" | --build-only) ;;
    *) usage; exit 1 ;;
esac

app=iosApp/build/Build/Products/Debug/Snowflake.app
# An open copy would come to the front instead of the new one
if [ -z "${1:-}" ] && pgrep -f "$PWD/$app/Contents/MacOS/" >/dev/null; then
    fail "Snowflake is already open. Quit it from the menu bar and try again"
fi

build_apple_app SnowflakeMac "platform=macOS,arch=arm64"
echo "Built $app"
[ "${1:-}" = --build-only ] && exit

open "$app"
echo "Opened Snowflake. Look for the snowflake in the menu bar"
