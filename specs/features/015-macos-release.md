# 015: Sharing the macOS app on GitHub

**Status:** proposed. The owner still has to settle the decisions at the end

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
- The personal team used to try the iOS app is free. It can't make a Developer ID certificate.

## Proposal

Start with what is free, and add Apple's signature without changing anything else once there is a membership.

1. **A script**, `iosApp/package_dmg.sh`, builds the app and makes the `.dmg`. It does the same on a Mac and in CI.
2. **A GitHub Actions workflow** that the owner starts by hand, from `main` only. It runs the macOS tests, runs the script,
   adds the attestation and creates a **draft** release with the `.dmg`. Nobody sees it until the owner publishes it.
3. **The release text** explains how to check the file and how to open the app:

   ```sh
   shasum -a 256 Snowflake.dmg
   gh attestation verify Snowflake.dmg -R aclima93/snowflake
   ```

4. **[Immutable releases](https://docs.github.com/en/code-security/concepts/supply-chain-security/immutable-releases)**,
   a setting of the repository. After publishing, nobody can replace the file or move its tag.
5. **Later, with a membership:** the workflow also signs the app and the image with Developer ID, sends the image to
   Apple and attaches Apple's answer to it (`notarytool` and `stapler`, both part of Xcode).

Only the job that creates the release gets permission to write to the repository. The jobs that build and test can only
read it.

## GitHub Actions or fastlane

| | GitHub Actions and a script | fastlane |
|---|---|---|
| Build and `.dmg` | Apple's own tools | Wraps the same tools. It has nothing of its own for a `.dmg` |
| Attestation | Built in | Not possible, it has to run in Actions anyway |
| Developer ID certificate | A [secret](https://docs.github.com/en/actions/guides/installing-an-apple-certificate-on-macos-runners-for-xcode-development) in the repository | [`match`](https://docs.fastlane.tools/actions/match/) keeps it encrypted in a private repository, which helps when several people or repositories share it |
| Notarization | `notarytool` | The `notarize` action, which wraps it |

We propose only GitHub Actions. The repository already has fastlane, but only to upload the Android app to Google Play.
It becomes useful here if the iOS app goes to TestFlight or the App Store, or if several people have to sign.

## Android vs iOS vs macOS

| | Android | iOS and iPadOS | macOS |
|---|---|---|---|
| Download from GitHub | Yes, an `.apk` in the original project's releases | Not possible in a simple way. Apple requires a store, TestFlight or a registered device | Yes, a `.dmg` |
| Who signs | The developer, with a key they make themselves | Apple's program | Apple's program, or people get a warning |

## Not in scope

The Mac App Store, updates from inside the app, Intel Macs, and releases of the original project.

## Risks

- Without Apple's signature, most people will stop at the warning, or learn to ignore warnings.
- An ad hoc signature changes with every version. macOS may then treat an update as another app, for example in the login
  items. This has to be tried.
- Certificates and keys in GitHub are valuable. They would go in a separate environment that needs the owner's approval
  for every use, and never be available to pull requests.
- GitHub's macOS machines are scarce, so a release can take hours to start.

## Acceptance criteria

1. One command makes the `.dmg` on a Mac, and the workflow uses the same one.
2. The workflow only runs when the owner starts it, and creates a draft release.
3. `gh attestation verify` accepts the published `.dmg`, and rejects it after changing one byte.
4. The hash on the release page is the hash of the downloaded file.
5. On another Mac, or another account, the app opens from the downloaded `.dmg` by following the release text.
6. With Developer ID: the same Mac opens it with no trip to System Settings, and `spctl` accepts it.

## Decisions for the owner

| | Question | Recommendation |
|---|---|---|
| 1 | Release without Apple's signature first? | Yes, marked as a pre-release for people who want to try it. Wait for Developer ID before recommending it to everyone |
| 2 | Whose Apple membership would sign it? | Bloco's, if it has one and agrees, because people see that name. Apple can [waive the fee](https://developer.apple.com/help/account/membership/fee-waivers/) for some nonprofits, but not for individuals |
| 3 | GitHub Actions, fastlane or both? | Only GitHub Actions, with a script |
| 4 | Turn on immutable releases? | Yes. It is a setting that only the owner can change |
| 5 | How to name versions? | Tags such as `macos-0.1`, so they don't mix with Android's |

The final bundle identifier (open question D) should be settled before the first public release. Changing it later makes
macOS treat the app as a different one, without the settings and statistics people had.
