# Decisions

Only the repository owner makes decisions. Open questions stay open until answered. Where the owner gave no
reason, "Why" records the main argument for the option chosen, to be corrected in review.

## Decided

| # | Decision | Why | Cost |
|---|---|---|---|
| 1 | Share code with Kotlin Multiplatform | The goal is to find its limits | Some Kotlin has to change to compile outside Android |
| 2 | iOS and iPadOS first, macOS if that goes well | Settles the main case before adding another platform | macOS problems may show up late, which decision 11 reduces |
| 3 | No iOS-only dependencies in `shared` | Keeps macOS possible | Some code stays in the app or needs an Apple-wide alternative |
| 4 | iOS 18 minimum (was 17) | Swift export needs it | Leaves out devices that can't run iOS 18 |
| 5 | Generate the Xcode project with XcodeGen | A short YAML file is readable in review; `.xcodeproj` changes are not | Contributors install a tool and regenerate the project |
| 6 | One pull request at a time | Decisions take effect before the next step starts | Slower than stacked pull requests |
| 7 | Specs before code | Behaviour is agreed while it is cheap to change | An extra review per feature |
| 8 | First version works only while the app is open | iOS has no equivalent of Android's long-running worker | Volunteers contribute less proxy time |
| 9 | Public fork, pull requests stay in it | Public repositories get free standard CI runners | Work in progress is visible |
| 10 | Upgrade Kotlin from 2.4.21 to 2.5 | Swift export needs it | Changes the Android build too, and moves the fork ahead of upstream |
| 11 | Compile `shared` for macOS from the start, without a macOS app | CI catches iOS-only code early | Slightly slower CI |
| 12 | Swift calls Kotlin through Swift export | Closer to Swift than Objective-C export | Still in Beta and weak with generics. Objective-C export is the fallback |
| 13 | Lint Swift with SwiftLint's default rules, only in `iosApp/` | The community's shared baseline, with no custom rules to maintain | Another tool to install and keep up to date |

## Open

| | Question | Options | Needed by |
|---|---|---|---|
| C | Who calls IPtProxy on Apple platforms? | **Swift**, through a Kotlin interface. **Kotlin**, by importing the library directly: more shared code, more build setup | Feature 5 |
| D | What bundle identifier? | `io.github.aclima93.snowflake` as a placeholder, or another | Before registering with Apple |
| E | Which kind of macOS app? | Native SwiftUI, or the iPad app on Apple silicon Macs. IPtProxy has no Mac Catalyst build | Feature 10 |
| F | Can a GPL-3.0 app go on the App Store? | Needs an answer from Bloco and possibly other copyright holders | Before any release |
