# Snowflake for iOS

SwiftUI app on top of the Kotlin code in [`shared`](../shared). Requires iOS 18 or later.

## Build

You need an Apple silicon Mac with Xcode, JDK 25, the Android SDK and [XcodeGen](https://github.com/yonaskolb/XcodeGen)
(`brew install xcodegen`).

```sh
cd iosApp
xcodegen generate
open Snowflake.xcodeproj
```

`Snowflake.xcodeproj` is generated and not committed. Change `project.yml` instead, then run
`xcodegen generate` again. Xcode builds the Kotlin code as part of every
build, using [Swift export](https://kotlinlang.org/docs/native-swift-export.html).

## Texts

`Sources/Localizable.xcstrings` is generated and not committed. `xcodegen generate` writes it from two places:

- [`app/src/main/res`](../app/src/main/res), Android's texts and translations. Both apps use them.
- [`Translations`](Translations), in the same format, for texts that only iOS has. A text here replaces Android's
  text with the same name.

To add or change a text, edit the `strings.xml` and run `xcodegen generate`. Swift then has it by name:
`stats_today` is `Text(.statsToday)`. A missing translation shows English.

## Test

The tests check that Swift can use the shared Kotlin code, and that no screen changed by accident:

```sh
cd iosApp
xcodegen generate
xcodebuild test -project Snowflake.xcodeproj -scheme Snowflake \
    -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=26.5' \
    -destination 'platform=iOS Simulator,name=iPad Pro 11-inch (M5),OS=26.5' \
    CODE_SIGNING_ALLOWED=NO
```

If Xcode is not the active developer directory, set `DEVELOPER_DIR` to
`/Applications/<your Xcode>.app/Contents/Developer` first.

### Snapshots

`Tests/ScreenSnapshots.swift` compares each screen with the images in `Tests/__Snapshots__`, in light and
dark mode. Use exactly these simulators, because the images depend on them:

| iOS | iPhone | iPad | Checked in |
|---|---|---|---|
| 26.5 | iPhone 17 Pro | iPad Pro 11-inch (M5) | CI and the Mac |
| 18.6 | iPhone 16 Pro | iPad Pro 11-inch (M4) | The Mac |
| 27 | Not recorded yet | Not recorded yet | |

All of them use Xcode 26.6. To test on iOS 18.6, install it with [xcodes](https://github.com/XcodesOrg/xcodes)
(`xcodes runtimes install "iOS 18.6"`) and use its simulators in the command above:

```sh
    -destination 'platform=iOS Simulator,name=iPhone 16 Pro,OS=18.6' \
    -destination 'platform=iOS Simulator,name=iPad Pro 11-inch (M4),OS=18.6' \
```

After changing a screen on purpose, put `TEST_RUNNER_SNAPSHOT_TESTING_RECORD=all` before `xcodebuild` to
record new images. That run always fails. Look at the images, then run the tests again without it.

## Lint

CI runs [SwiftLint](https://github.com/realm/SwiftLint) with its default rules and fails on any violation.
To check locally, install it (`brew install swiftlint`) and run:

```sh
cd iosApp
swiftlint lint --strict
```
