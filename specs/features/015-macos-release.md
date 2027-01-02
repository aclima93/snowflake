# 015: Sharing the macOS app on GitHub

**Status:** in development. The owner settled its decisions (65 to 69 and 100)

## Purpose

Let people download the macOS app (feature 10) from GitHub as a `.dmg`, and let them check that it is the app this
repository built.

## Three different checks

| | What it proves | Who checks it | Cost |
|---|---|---|---|
| Hash (SHA-256) | The download is the file on the release page | People, by hand | None. GitHub [shows it](https://github.blog/changelog/2025-06-03-releases-now-expose-digests-for-release-assets/) for every file in a release |
| [Attestation](https://docs.github.com/en/actions/concepts/security/artifact-attestations) | GitHub Actions built the file, from a known commit of this repository | People, with one `gh` command | None for public repositories |
| [Developer ID and notarization](https://developer.apple.com/support/developer-id) | Apple knows the developer and found no known malware | macOS, by itself | A paid [Apple Developer Program](https://developer.apple.com/programs/) membership |

Only the last one lets people open the app normally. Without it, macOS blocks the first launch. People then have to go to
System Settings > Privacy & Security and click [Open Anyway](https://support.apple.com/en-us/102445). Since macOS 15
[Control-click no longer works](https://developer.apple.com/news/?id=saqachfa) for this. Apple warns against it, and we
would be asking people who care about security to do it.

A hash alone is weak: whoever could replace the file could also replace a hash that we write next to it. The attestation
is stronger, because it is also in a public log that can't be changed. Neither says that the code itself is safe.

## What we tried

On the owner's Mac, with the app as it is in development:

- `xcodebuild archive` and Apple's `hdiutil` made a 13 MB `.dmg` with the app and a shortcut to Applications. It needed
  no other tools.
- The app only has an ad hoc signature, which names no developer. macOS's own check, `spctl`, rejects the app and the
  image, as expected.
- Downloaded with a browser, the app doesn't open at first: "Apple could not verify "Snowflake.app" is free of malware".
  The browser marks the file as downloaded, and that mark makes macOS look for Apple's check. An app built on the same Mac
  has no mark, so it opens without the message.
- Some releases in GitHub Actions waited hours for a free Mac, and some never started.
- Two builds of the same code, in the same folder and without their signatures, differ in 3 of 32 files. In the main
  program it is 141 bytes of 32 MB: an identifier, and an order that changes every time. So other people can't yet build
  the app and get exactly the same file.
- The personal team used to try the iOS app is free. It can't make a Developer ID certificate.

## How it works

Start with what is free, and add Apple's signature once there is a membership. fastlane runs the steps and GitHub Actions
runs fastlane, so the iOS app can use the same pipeline for TestFlight.

1. **A fastlane lane**, `mac dmg`, builds the app and makes the `.dmg`. It does the same on a Mac and in CI.
2. **A GitHub Actions workflow** for public releases, that the owner starts by hand, from `main` only. It runs the macOS
   tests, runs the lane, adds the attestation and creates a **draft** pre-release with the `.dmg`. Nobody sees it until the
   owner publishes it.
3. **A script**, `scripts/macos-release.sh`, for tests, that the owner runs on their own Mac when they don't want to wait for
   GitHub. It stops unless the code is the latest `main`, with no other changes, and the version is new. The draft says that
   it is only for testing, because nobody else can check which code it came from.
4. **The release text** explains how to check the file and how to open the app:

   ```sh
   shasum -a 256 Snowflake.dmg
   gh attestation verify Snowflake.dmg -R aclima93/snowflake
   ```

   The workflow puts the name of its own repository in that command, so the same files work in Bloco's repository.

5. **[Immutable releases](https://docs.github.com/en/code-security/concepts/supply-chain-security/immutable-releases)**,
   a setting of the repository. After publishing, nobody can replace the file or move its tag.

Each version has one draft. The workflow and the script both update it, and replace its title, text and file together. So
the workflow has to run last, before publishing.

The attestation proves that GitHub built the file, but not with which tools. So the workflow uses a fixed version of XcodeGen
and checks its hash. GitHub actions follow their major version, such as `v6`, and Xcode is the one that GitHub's Mac has.

Only the job that creates the release gets permission to write to the repository. The job that builds and tests can only
read it.

## Later, with an Apple membership

| Step | macOS | iOS |
|---|---|---|
| Certificates | [`match`](https://docs.fastlane.tools/actions/match/) with a Developer ID, kept encrypted in a private repository | `match` with a distribution certificate |
| In CI | [`setup_ci`](https://docs.fastlane.tools/actions/setup_ci/) keeps them in a keychain that lasts only for the run | The same |
| Send to Apple | `notarize` | [`upload_to_testflight`](https://docs.fastlane.tools/getting-started/ios/beta-deployment/) |
| People get it from | The same GitHub release, now without a warning | TestFlight. Each build lasts [90 days](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview/), and Apple may review it first for people outside the team |

Apple also wants to know, in a `PrivacyInfo.xcprivacy` file, why the iOS app and its widgets use some system functions. Both
have one. CI builds the iOS app for real devices on `main`, so that errors show before the day of an upload.

TestFlight and Developer ID need the same membership, so one is enough for both. We don't write these lanes before we can
try them.

## What does what

| | fastlane | GitHub Actions | Script |
|---|---|---|---|
| Runs | On a Mac and in CI | Only in CI | On a Mac |
| Build, certificates, notarization, TestFlight | Yes | No | No |
| `.dmg` | A lane that calls Apple's `hdiutil`, because fastlane has no action for it | No | No |
| Tests | No | Yes | No. CI already runs them for every pull request |
| Draft release | No | Yes, to publish | Yes, for testing |
| Attestation | No | Yes | No |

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
- Certificates and keys in GitHub are valuable. They would go in a separate environment that needs the owner's approval
  for every use, and never be available to pull requests.
- GitHub's macOS machines are scarce, so a public release can take hours to start.
- Someone could publish a draft made by the script by mistake. Its title and text say not to.

## Acceptance criteria

1. `bundle exec fastlane mac dmg` makes the `.dmg` on a Mac, and the workflow runs the same lane.
2. The workflow only runs when the owner starts it, and creates a draft release or updates the one there is.
3. `gh attestation verify` accepts the published `.dmg`, and rejects it after changing one byte.
4. The hash on the release page is the hash of the downloaded file.
5. On another Mac, or another account, the app opens from the downloaded `.dmg` by following the release text.
6. The script stops, and changes nothing on GitHub, with changes that aren't in a commit, outside the latest `main`, or when
   the version is already published.
7. With Developer ID: the same Mac opens it with no trip to System Settings, and `spctl` accepts it.

## Before the first public release

- Settle the final bundle identifier (open question D). Changing it later makes macOS treat the app as a different one,
  without the settings and statistics people had.
- Settle if a GPL-3.0 app can go on the App Store (open question F) before using TestFlight, which has Apple's terms too.
- Ask Bloco if it has an Apple membership and agrees to sign the app. People see that name. Apple can
  [waive the fee](https://developer.apple.com/help/account/membership/fee-waivers/) for some nonprofits, but not for
  individuals.
