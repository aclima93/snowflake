An early version of Snowflake for Mac, for people who want to try it. It needs macOS 15 or later and an Apple silicon Mac.

## Install

1. Open `Snowflake.dmg` and drag Snowflake to Applications.
2. Check the download as described below.
3. Open Snowflake. macOS says "Snowflake.app" Not Opened, because Apple hasn't checked this app. Click **Done**.
4. In System Settings > Privacy & Security, scroll down to Security and click **Open Anyway**.
   [Apple explains this step](https://support.apple.com/en-us/102445).

macOS says this about every app that Apple hasn't checked. It doesn't mean that it found a problem, or that there is none.

Only do step 4 if the check passes.

## Check the download

This confirms that your file is the one in this release. Compare the result with the SHA-256 next to the file, below:

```sh
shasum -a 256 Snowflake.dmg
```

[GitHub's command line tool](https://cli.github.com) can compare them for you:

```sh
gh release verify-asset TAG Snowflake.dmg -R REPOSITORY
```
