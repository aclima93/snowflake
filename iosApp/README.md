# Snowflake for iOS

SwiftUI app on top of the Kotlin code in [`shared`](../shared). Requires iOS 17 or later.

## Build

You need a Mac with Xcode, JDK 25, the Android SDK and [XcodeGen](https://github.com/yonaskolb/XcodeGen)
(`brew install xcodegen`).

```sh
cd iosApp
xcodegen generate
open Snowflake.xcodeproj
```

`Snowflake.xcodeproj` is generated and not committed. Change `project.yml` instead, then run
`xcodegen generate` again. Xcode builds the Kotlin framework as part of every build.
