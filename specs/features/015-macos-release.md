# 015: Sharing the macOS app on GitHub

**Status:** in development. The owner settled its decisions (65 to 69 and 100)

## Purpose

Let people download the macOS app (feature 10) from GitHub as a `.dmg`, and let them check that it is the file the owner
published.

## Four different checks

| | What it proves | Who checks it | Cost |
|---|---|---|---|
| Hash (SHA-256) | The download is the file on the release page | People, by hand | None. GitHub [shows it](https://github.blog/changelog/2025-06-03-releases-now-expose-digests-for-release-assets/) for every file in a release |
| [Release attestation](https://docs.github.com/en/code-security/concepts/supply-chain-security/immutable-releases) | The download is the file that was published, and nobody replaced it since | People, with one `gh` command | None. GitHub makes it when an immutable release is published |
| [Build attestation](https://docs.github.com/en/actions/concepts/security/artifact-attestations) | GitHub Actions built the file, from a known commit of this repository | People, with one `gh` command | Every release has to be built in GitHub Actions |
| [Developer ID and notarization](https://developer.apple.com/support/developer-id) | Apple knows the developer and found no known malware | macOS, by itself | A paid [Apple Developer Program](https://developer.apple.com/programs/) membership |

We use the first two. Only the last one lets people open the app normally. Without it, macOS blocks the first launch.
People then have to go to System Settings > Privacy & Security and click [Open
Anyway](https://support.apple.com/en-us/102445). Since macOS 15 [Control-click no longer
works](https://developer.apple.com/news/?id=saqachfa) for this. Apple warns against it, and we would be asking people
who care about security to do it.

A hash alone is weak: whoever could replace the file could also replace a hash that we write next to it. The release
attestation is stronger, because GitHub signs it and then locks the file. Neither says which code the file came from. Only
a build attestation does, and it needs GitHub Actions. People have to trust the owner for that, or build the app themselves.

## What we tried

On the owner's Mac, with the app as it is in development:

- `xcodebuild archive` and Apple's `hdiutil` made a 13 MB `.dmg` with the app and a shortcut to Applications. It needed
  no other tools.
- The app only has an ad hoc signature, which names no developer. macOS's own check, `spctl`, rejects the app and the
  image, as expected.
- Downloaded with a browser, the app doesn't open at first: "Apple could not verify "Snowflake.app" is free of malware".
  The browser marks the file as downloaded, and that mark makes macOS look for Apple's check. An app built on the same Mac
  has no mark, so it opens without the message.
- Releases built in GitHub Actions waited hours for a free Mac, and some never started.
- The personal team used to try the iOS app is free. It can't make a Developer ID certificate.

## How it works

Start with what is free, and add Apple's signature once there is a membership. The owner makes each release on their own
Mac. fastlane builds the app, so the iOS app can use the same tool for TestFlight.

1. **A fastlane lane**, `mac dmg`, builds the app and makes the `.dmg`.
2. **A script**, `scripts/macos-release.sh`, that the owner runs. It stops unless the code is the latest `main`, with no
   other changes, and the version is new. Then it runs the lane, puts the `.dmg` in a **draft** pre-release and checks that
   GitHub has the same file. Nobody sees the draft until the owner publishes it. Running it again updates the same draft.
3. **The release text** explains how to check the file and how to open the app:

   ```sh
   shasum -a 256 Snowflake.dmg
   gh release verify-asset macos-0.1 Snowflake.dmg -R aclima93/snowflake
   ```

   The script puts the version and the name of its own repository in that command, so the same files work in Bloco's
   repository. The command only works after publishing.

4. **[Immutable releases](https://docs.github.com/en/code-security/concepts/supply-chain-security/immutable-releases)**,
   a setting of the repository. After publishing, nobody can replace the file or move its tag.

The script runs no tests. CI already runs them for every pull request, and `main` only takes pull requests that pass, unless
the owner overrides it.

## Later, with an Apple membership

| Step | macOS | iOS |
|---|---|---|
| Certificates | [`match`](https://docs.fastlane.tools/actions/match/) with a Developer ID, kept encrypted in a private repository | `match` with a distribution certificate |
| Send to Apple | `notarize` | [`upload_to_testflight`](https://docs.fastlane.tools/getting-started/ios/beta-deployment/) |
| People get it from | The same GitHub release, now without a warning | TestFlight. Each build lasts [90 days](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview/), and Apple may review it first for people outside the team |

Apple also wants to know, in a `PrivacyInfo.xcprivacy` file, why the iOS app and its widgets use some system functions. Both
have one. CI builds the iOS app for real devices on `main`, so that errors show before the day of an upload.

TestFlight and Developer ID need the same membership, so one is enough for both. We don't write these lanes before we can
try them.

## What does what

| | fastlane | Script | GitHub |
|---|---|---|---|
| Tests | No | No | Yes, for every pull request |
| Build, certificates, notarization, TestFlight | Yes | No | No |
| `.dmg` | A lane that calls Apple's `hdiutil`, because fastlane has no action for it | No | No |
| Draft release | No | Yes | No |
| Hash and release attestation | No | Compares the hash | Yes |

The repository already used fastlane to upload the Android app to Google Play. That lane doesn't change.

## Android vs iOS vs macOS

| | Android | iOS and iPadOS | macOS |
|---|---|---|---|
| Download from GitHub | Yes, an `.apk` in the original project's releases | Not possible in a simple way. Apple requires a store, TestFlight or a registered device | Yes, a `.dmg` |
| Who signs | The developer, with a key they make themselves | Apple's program | Apple's program, or people get a warning |

## Not in scope

The Mac App Store, the TestFlight lane itself, updates from inside the app, Intel Macs, and releases of the original project.

## Risks

- Without Apple's signature, most people will stop at the warning, or learn to ignore warnings.
- An ad hoc signature changes with every version. macOS may then treat an update as another app, for example in the login
  items. This has to be tried.
- Nobody can confirm which code a release was built from. A problem on the owner's Mac could end up in the app.
- Each Mac has its own versions of Xcode, XcodeGen and fastlane, so two releases may not be built with the same tools.
- Later, the certificates stay on the Mac of whoever makes the releases, and never in the repository.

## Acceptance criteria

1. `scripts/macos-release.sh` makes the `.dmg` and a draft release with it. Running it again updates that draft.
2. It stops, and changes nothing on GitHub, with changes that aren't in a commit, outside the latest `main`, or when the
   version is already published.
3. `gh release verify-asset` accepts the published `.dmg`, and rejects it after changing one byte.
4. The hash on the release page is the hash of the downloaded file.
5. On another Mac, or another account, the app opens from the downloaded `.dmg` by following the release text.
6. With Developer ID: the same Mac opens it with no trip to System Settings, and `spctl` accepts it.

## Before the first public release

- Settle the final bundle identifier (open question D). Changing it later makes macOS treat the app as a different one,
  without the settings and statistics people had.
- Settle if a GPL-3.0 app can go on the App Store (open question F) before using TestFlight, which has Apple's terms too.
- Ask Bloco if it has an Apple membership and agrees to sign the app. People see that name. Apple can
  [waive the fee](https://developer.apple.com/help/account/membership/fee-waivers/) for some nonprofits, but not for
  individuals.
