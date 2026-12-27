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

## Test

The tests check that Swift can use the shared Kotlin code:

```sh
cd iosApp
xcodegen generate
xcodebuild test -project Snowflake.xcodeproj -scheme Snowflake \
    -destination 'platform=iOS Simulator,name=iPhone 17 Pro' CODE_SIGNING_ALLOWED=NO
```

If Xcode is not the active developer directory, set `DEVELOPER_DIR` to
`/Applications/<your Xcode>.app/Contents/Developer` first.

## Lint

CI runs [SwiftLint](https://github.com/realm/SwiftLint) with its default rules and fails on any violation.
To check locally, install it (`brew install swiftlint`) and run:

```sh
cd iosApp
swiftlint lint --strict
```
