#!/bin/bash
# Generates the Xcode project of the iOS and macOS apps, with their texts and icons
#
# Usage: bash scripts/generate.sh

set -euo pipefail
source "$(dirname "$0")/common.sh"

[ $# = 0 ] || { usage; exit 1; }
generate_project
