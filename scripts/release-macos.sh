#!/bin/bash
# Makes the macOS .dmg on this Mac and creates a draft release on GitHub
#
# It starts the "macOS release" workflow, and a GitHub runner that only accepts that job and is removed after it.
# Only administrators of the repository can do it, because GitHub lets nobody else create runners.
#
# Usage: bash scripts/release-macos.sh

set -euo pipefail
source "$(dirname "$0")/common.sh"
[ $# -eq 0 ] || { usage; exit 1; }

workflow=.github/workflows/macos-release.yml

# Refuses every other job. GitHub doesn't let workflows change these variables
write_guard() { # file, repository, user, commit
    cat >"$1" <<GUARD
#!/bin/bash
check() {
    [ "\$2" = "\$3" ] && return
    echo "::error::This Mac refused the job: \$1 is '\$2', not '\$3'"
    exit 1
}
check repository "\${GITHUB_REPOSITORY:-}" '$2'
check event "\${GITHUB_EVENT_NAME:-}" workflow_dispatch
check user "\${GITHUB_ACTOR:-}" '$3'
check "user who started it again" "\${GITHUB_TRIGGERING_ACTOR:-}" '$3'
check workflow "\${GITHUB_WORKFLOW_REF:-}" '$2/$workflow@refs/heads/main'
check commit "\${GITHUB_SHA:-}" '$4'
GUARD
    chmod +x "$1"
}

clean_up() {
    trap - EXIT INT TERM
    [ -z "${run:-}" ] || gh run cancel "$run" -R "$repository" >/dev/null 2>&1 || true
    # GitHub already removed it if it ran a job
    [ -z "${runner:-}" ] || gh api -X DELETE "repos/$repository/actions/runners/$runner" >/dev/null 2>&1 || true
    [ -z "${folder:-}" ] || rm -rf "$folder"
}

download_runner() {
    local asset name url digest
    asset=$(gh api repos/actions/runner/releases/latest \
        --jq '.assets[] | select(.name | test("^actions-runner-osx-arm64-[0-9.]+\\.tar\\.gz$")) | [.name, .browser_download_url, .digest] | @tsv')
    IFS=$'\t' read -r name url digest <<<"$asset"
    [[ $digest == sha256:* ]] || fail "GitHub gives no hash for its runner"
    echo "Downloading $name..."
    curl --fail --silent --show-error --location --output "$folder/runner.tar.gz" "$url"
    echo "${digest#sha256:}  $folder/runner.tar.gz" | shasum -a 256 --check --quiet
    mkdir "$folder/runner"
    tar -xzf "$folder/runner.tar.gz" -C "$folder/runner"
}

main() {
    need gh "Install it with: brew install gh"
    need bundle "Install Ruby"
    [ "$(uname -m)" = arm64 ] || fail "The app is only for Macs with Apple silicon"
    find_xcode
    find_android_sdk

    # Not gh's own choice, which for a fork can be the original repository
    repository=$(git remote get-url origin | sed -E 's#^.*github\.com[:/]##; s#\.git$##')
    [ "$(gh api "repos/$repository" --jq .permissions.admin)" = true ] || fail "You are not an administrator of $repository"
    local user commit label config url
    user=$(gh api user --jq .login)
    commit=$(gh api "repos/$repository/commits/main" --jq .sha)
    echo "Releasing $repository from main (${commit:0:7}) as $user"

    trap clean_up EXIT
    trap 'exit 1' INT TERM
    folder=$(mktemp -d)
    write_guard "$folder/guard.sh" "$repository" "$user" "$commit"
    download_runner

    # Nobody can aim another job at this runner, because its only label is a new secret until our job uses it
    label=macos-release-$(openssl rand -hex 16)
    config=$(gh api -X POST "repos/$repository/actions/runners/generate-jitconfig" \
        -f name="$label" -F runner_group_id=1 -f "labels[]=$label" --jq '[.runner.id, .encoded_jit_config] | @tsv')
    IFS=$'\t' read -r runner config <<<"$config"

    gh workflow run "$(basename "$workflow")" -R "$repository" --ref main -f runner="$label" >/dev/null
    for _ in {1..20}; do
        sleep 3
        run=$(gh run list -R "$repository" -w "$(basename "$workflow")" -u "$user" -c "$commit" -L 1 \
            --json databaseId,status --jq '.[] | select(.status != "completed") | .databaseId')
        [ -n "$run" ] && break
    done
    [ -n "$run" ] || fail "The workflow didn't start"
    url=https://github.com/$repository/actions/runs/$run
    echo "Started $url"

    # Only what the build needs from this Mac. The runner removes its configuration from what the job can see
    (cd "$folder/runner" && env -i \
        HOME="$HOME" USER="$USER" LOGNAME="$USER" PATH="$PATH" TMPDIR="${TMPDIR:-/tmp}" LANG=en_US.UTF-8 \
        ANDROID_HOME="$ANDROID_HOME" ${DEVELOPER_DIR:+DEVELOPER_DIR="$DEVELOPER_DIR"} \
        ACTIONS_RUNNER_HOOK_JOB_STARTED="$folder/guard.sh" ACTIONS_RUNNER_INPUT_JITCONFIG="$config" \
        ./run.sh)

    echo "Waiting for GitHub to create the release..."
    gh run watch "$run" -R "$repository" --exit-status >/dev/null || fail "It failed. See $url"
    run=
    echo "Created a draft in https://github.com/$repository/releases"
}

# Tests load this file to try the guard
[ "${BASH_SOURCE[0]}" != "$0" ] || main
