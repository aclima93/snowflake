An early version of Snowflake for Mac, for people who want to try it. It needs macOS 15 or later and an Apple silicon Mac.

## Install

1. Open `Snowflake.dmg` and drag Snowflake to Applications.
2. Open Snowflake. macOS says that it can't check the app, because Apple hasn't signed it yet. Close that message.
3. Check the download as described below.
4. In System Settings > Privacy & Security, scroll down to Security and click **Open Anyway**.
   [Apple explains this step](https://support.apple.com/en-us/102445).

Only do step 4 if the check passes.

## Check the download

With [GitHub's command line tool](https://cli.github.com), this confirms that the file came from this repository's release
workflow, and from which version of the code. The workflow runs on a maintainer's Mac:

```sh
gh attestation verify Snowflake.dmg -R REPOSITORY
```

Without it, compare the result of this command with the SHA-256 next to the file, below:

```sh
shasum -a 256 Snowflake.dmg
```
