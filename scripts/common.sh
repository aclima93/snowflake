# Shared by the other scripts. Not meant to run on its own

cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1

fail() {
    echo "error: $*" >&2
    exit 1
}

usage() {
    # The comment at the top of the script
    sed -n '2,/^$/s/^# \{0,1\}//p' "$0"
}

if [ "${1:-}" = --help ]; then
    usage
    exit
fi

need() {
    command -v "$1" >/dev/null || fail "$1 is missing. $2"
}

need_java() {
    # macOS has a java command that only says that Java is missing
    java -version >/dev/null 2>&1 || fail "Java is missing. Install JDK 25"
}

# Gradle needs the Android SDK even for the iOS and macOS apps
find_android_sdk() {
    [ -n "${ANDROID_HOME:-}" ] && return
    if [ -f local.properties ]; then
        ANDROID_HOME=$(sed -n 's/^sdk\.dir=//p' local.properties)
    fi
    if [ -z "${ANDROID_HOME:-}" ]; then
        ANDROID_HOME=$HOME/Library/Android/sdk
        [ -d "$ANDROID_HOME" ] || ANDROID_HOME=$HOME/Android/Sdk
    fi
    [ -d "$ANDROID_HOME" ] || fail "The Android SDK is missing. Install it and set ANDROID_HOME"
    export ANDROID_HOME
}

# Uses the newest Xcode when the Mac is set to Apple's Command Line Tools, which can't build apps
find_xcode() {
    [ "$(uname)" = Darwin ] || fail "The iOS and macOS apps need a Mac"
    xcodebuild -version >/dev/null 2>&1 && return
    local xcode
    xcode=$(find /Applications -maxdepth 1 \( -name 'Xcode.app' -o -name 'Xcode[-_]*.app' \) | sort -V | tail -1)
    [ -n "$xcode" ] || fail "Xcode is missing"
    export DEVELOPER_DIR=$xcode/Contents/Developer
    xcodebuild -version >/dev/null || fail "Open $xcode once to finish installing it"
    echo "Using $xcode"
}

generate_project() {
    need xcodegen "Install it with: brew install xcodegen"
    (cd iosApp && xcodegen generate --quiet)
    echo "Generated iosApp/Snowflake.xcodeproj"
}

build_apple_app() { # scheme, destination
    need_java
    find_android_sdk
    find_xcode
    generate_project
    echo "Building $1..."
    xcodebuild build -quiet \
        -project iosApp/Snowflake.xcodeproj \
        -scheme "$1" \
        -destination "$2" \
        -derivedDataPath iosApp/build
}

# Creates the draft release, or updates the one there is, so that there is only one for each version
update_macos_draft() { # repository, version, commit, title, notes, .dmg
    local tag=macos-$2 action=create draft hash uploaded
    draft=$(gh release list -R "$1" --limit 100 --json tagName --jq ".[] | select(.tagName == \"$tag\") | .tagName")
    [ -z "$draft" ] || action=edit
    gh release "$action" "$tag" -R "$1" --draft --prerelease --target "$3" --title "$4" --notes-file "$5"
    gh release upload "$tag" "$6" -R "$1" --clobber

    hash=$(shasum -a 256 "$6" | cut -d' ' -f1)
    uploaded=$(gh release view "$tag" -R "$1" --json assets --jq '.assets[] | select(.name == "Snowflake.dmg") | .digest')
    [ "$uploaded" = "sha256:$hash" ] || fail "The file on GitHub isn't the one made here. Run this again"
    echo "The draft $tag has the .dmg made from ${3:0:7}, with the SHA-256 $hash"
}
