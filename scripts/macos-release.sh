#!/bin/bash
# Makes the .dmg of the macOS app and puts it in a draft release on GitHub, which stays hidden until someone publishes it
# With --build-only, it only makes the .dmg, from the code as it is
#
# Usage: bash scripts/macos-release.sh [--build-only]

set -euo pipefail
source "$(dirname "$0")/common.sh"

case "${*:-}" in
    "" | --build-only) ;;
    *) usage; exit 1 ;;
esac

dmg=iosApp/build/release/Snowflake.dmg

make_dmg() {
    need fastlane "Install it with: brew install fastlane"
    need xcodegen "Install it with: brew install xcodegen"
    need_java
    find_android_sdk
    find_xcode
    LC_ALL=en_US.UTF-8 FASTLANE_OPT_OUT_USAGE=1 FASTLANE_SKIP_UPDATE_CHECK=1 fastlane mac dmg
    hdiutil verify -quiet "$dmg" || fail "$dmg is damaged"
}

if [ "${1:-}" = --build-only ]; then
    make_dmg
    echo "Made $dmg"
    exit
fi

need gh "Install it with: brew install gh"
# In a fork, gh may choose the original repository, so every command gets the name of this one
repository=$(gh repo view "$(git remote get-url origin)" --json nameWithOwner --jq .nameWithOwner)

# The release says which commit it was made from, so the code has to be exactly that commit
[ -z "$(git -c core.fileMode=false status --porcelain)" ] || fail "There are changes that aren't in a commit"
git fetch --quiet origin main
commit=$(git rev-parse HEAD)
[ "$commit" = "$(git rev-parse FETCH_HEAD)" ] || fail "This isn't the latest main. Run: git switch main && git pull"

version=$(awk -F'"' '/^  SnowflakeMac:/ { mac = 1 } mac && /MARKETING_VERSION:/ { print $2; exit }' iosApp/project.yml)
[ -n "$version" ] || fail "iosApp/project.yml has no MARKETING_VERSION for SnowflakeMac"
tag=macos-$version
# Only published releases have a tag
if [ -n "$(git ls-remote --tags origin "refs/tags/$tag")" ]; then
    fail "$tag is already published. Change MARKETING_VERSION of SnowflakeMac in iosApp/project.yml"
fi

make_dmg

notes=iosApp/build/release/notes.md
sed -e "s|REPOSITORY|$repository|" -e "s|TAG|$tag|" .github/macos-release-notes.md >"$notes"
draft=$(gh release list -R "$repository" --limit 100 --json tagName --jq ".[] | select(.tagName == \"$tag\") | .tagName")
if [ -z "$draft" ]; then
    gh release create "$tag" -R "$repository" --draft --prerelease --target "$commit" \
        --title "Snowflake for macOS $version" --notes-file "$notes"
else
    gh release edit "$tag" -R "$repository" --draft --prerelease --target "$commit" \
        --title "Snowflake for macOS $version" --notes-file "$notes"
fi
gh release upload "$tag" "$dmg" -R "$repository" --clobber

hash=$(shasum -a 256 "$dmg" | cut -d' ' -f1)
uploaded=$(gh release view "$tag" -R "$repository" --json assets --jq '.assets[] | select(.name == "Snowflake.dmg") | .digest')
[ "$uploaded" = "sha256:$hash" ] || fail "The file on GitHub isn't the one made here. Run this again"

echo "The draft $tag has the .dmg made from ${commit:0:7}, with the SHA-256 $hash"
echo "Try it, then publish it in https://github.com/$repository/releases"
