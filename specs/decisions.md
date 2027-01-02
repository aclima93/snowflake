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
| 6 | One pull request in review at a time. The next can start as a draft, and becomes ready once its decisions are made | Work can start early, but nothing is reviewed before its questions are answered | A draft may need rework when a decision goes the other way |
| 7 | Specs before code | Behaviour is agreed while it is cheap to change | An extra review per feature |
| 8 | First version works only while the app is open | iOS has no equivalent of Android's long-running worker | Volunteers contribute less proxy time |
| 9 | Public fork, pull requests stay in it | Public repositories get free standard CI runners | Work in progress is visible |
| 10 | Upgrade Kotlin from 2.4.21 to 2.5 | Swift export needs it | Changes the Android build too, and moves the fork ahead of upstream |
| 11 | Compile `shared` for macOS from the start, without a macOS app | CI catches iOS-only code early | Slightly slower CI |
| 12 | Swift calls Kotlin through Swift export | Closer to Swift than Objective-C export | Still in Beta and weak with generics. Objective-C export is the fallback |
| 13 | Lint Swift with SwiftLint's default rules, only in `iosApp/` | The community's shared baseline, with no custom rules to maintain | Another tool to install and keep up to date |
| 14 | Snapshot test the iOS app, in CI first and on the owner's Mac later | Shows the app in every pull request | Images must be updated whenever a screen changes on purpose |
| 15 | Use `swift-snapshot-testing` for iOS snapshots | The owner asked for few dependencies, community support and recent updates. It is the usual choice for Swift, was released in October 2026, and the part we use depends only on Apple frameworks | Xcode still downloads two packages that other parts of it need, and snapshots must be compared on the same simulator |
| 16 | Snapshot test the Android app too, with Google's Compose tool | A small change that also shows whether moving code alters the Android screens | The tool is in alpha, so its setup may change |
| 17 | Snapshot more than one iOS version: 18 (our minimum), 26 and 27 | Finds screens that break on versions we support | Three sets of images. Free CI machines with Xcode 26 have no iOS 18, and iOS 27 needs a second scarce machine, so those two run only on the Mac and can't block a pull request automatically |
| 18 | Use Xcode only from the command line, on the owner's Mac too. No self-hosted GitHub runner | The same commands work in CI and on the Mac, and no pull request can run code on it. Settles open question I | Tests on the Mac run only when someone starts them |
| 19 | Write Swift tests with Swift Testing, not XCTest | Apple's newer framework, and it comes with Xcode, so there is no new dependency | Fewer examples and tools than XCTest has |
| 20 | Don't tell Compose that the shared models are stable, unless a screen turns out to be slow | No extra configuration for a problem nobody has seen | Some Android screens may redraw more often, and we have not measured it |
| 21 | Take iOS snapshots on real iPhone and iPad simulators | The iPad layout is the real one, not an iPhone drawing at iPad size | CI has to start two simulators, and the images only match those models |
| 22 | Ignore color differences of up to 2% per pixel in iOS snapshots | Two Macs can draw the same screen slightly differently | A very subtle color change can go unnoticed. Can be stricter once CI has compared the images |
| 23 | Swift calls IPtProxy on Apple platforms, through a Kotlin interface | The Android and Apple versions of the library are separate, so shared code can't import one for both. This keeps the build simple and the logic shared | A small class in Swift, and one in the Android app |
| 24 | Shared code logs with Timber on Android and `NSLog` on Apple platforms, only in debug builds | No new dependency, and both platforms behave the same | Release builds leave no logs to help find a problem |
| 25 | Use the SQLite that comes with Room's library on Apple platforms, as an experiment | It works on iOS and macOS today, and every device gets the same version | The app gets larger |
| 26 | On iOS, save preferences and statistics only on the device, and keep them out of iCloud and computer backups | The data never leaves the device | Android's backup does include them, so on iOS a new or restored device starts from zero |
| 27 | SwiftUI screens follow a view model through our own small `@Observable` Swift class, which reads Swift export's `StateFlow` | It is SwiftUI's native way to follow state, the view models stay shared in Kotlin, and there is no new dependency | A little Swift code to maintain |
| 28 | The iOS home screen has the parts, order and colors of the Android one, with Apple's own controls | Recognizable as the same app, and familiar to iPhone users | Two sets of screens to keep alike |
| 29 | Until feature 11, stop the proxy when the user leaves the iOS app, start it again when they return, and explain it on the screen | iOS suspends the app anyway, so clients get a clean stop | Volunteers help only while they look at the app |
| 30 | Keep the screen on while the proxy is active and the device is charging | Locking the device stops the proxy. Orbot does the same in its volunteer mode, also on battery | On battery, the proxy stops when the screen locks by itself |
| 31 | Show the buttons for settings, statistics and about only once those screens exist | No buttons that do nothing | The first version can't change settings |
| 32 | Also run on iOS in the background, silently, when the system allows it, with an option for only while charging. Replaces decision 8 | Volunteers can help without keeping the app open | iOS chooses when and for how long, so it will run far less than on Android |
| 33 | On Apple platforms, Low Data Mode counts as a metered network, even on Wi-Fi | People turn it on to use less data | The proxy does not run on a Wi-Fi network with it on, unless "Wi-Fi only" is off |
| 34 | Until feature 11, the notice says: "Snowflake only helps while this app is open and connected to Wi-Fi. It stops when you leave the app or lock the screen." | Tells people what to expect | Has to change with feature 11 |
| 35 | "Charging only" works on iOS as on Android: off by default, and also applied while the app is open | One meaning on every platform | On battery, iOS may run the proxy even less |
| 36 | Build the iOS settings screen right after feature 11, which uses the default settings until then | Keeps each change small | "Charging only" can't be turned on until then |
| 37 | With feature 11, the notice says: "Keep this app open on Wi-Fi to help the most. When it is closed, iOS decides when Snowflake can run." Replaces decision 34 | Tells people what they can do, without promising when iOS runs it | |
| 38 | The iOS settings screen opens as a sheet over the home screen, with a close button | Closest to Android's screen, which has an "X" | |
| 39 | iOS keeps the Android texts wherever possible. In settings, only the one that names Android changes | Parity between platforms | "Unmetered network" is not a common term on iOS |
| 40 | The iOS home notice mentions only the conditions that are on in settings | A fixed text would be wrong for some settings | More variants to translate |
| 41 | Warn in settings when "Background App Refresh" is off for the app, with a button to turn it on | Without it, "Run in the background" silently does nothing | |
| 42 | iOS statistics columns are as wide as their content, and text shrinks only when it can't fit | SwiftUI has no sliding text, and sliding text is harder to read | Very large text sizes are not fully respected on an iPhone |
| 43 | VoiceOver reads the iOS statistics one row at a time | On its own, a number doesn't say what it counts | Differs from Android, where TalkBack reads each cell |
| 44 | No hardcoded texts on iOS. Each one is a key in `Localizable.xcstrings`, with Android's name for the same text | Keys fail the build when missing, and shared names let iOS reuse Android's translations later | Until then, the English texts exist in both apps |
| 45 | The iOS about screen names Onion Browser instead of Tor Browser | There is no Tor Browser for iOS, and people could find a fake one | One text can't reuse Android's translations as they are |
| 46 | The iOS about screen keeps "Bloco, an Android studio" | It describes Bloco, not this app | It can read oddly on an iPhone |
| 47 | `Localizable.xcstrings` is generated from Android's `strings.xml` files and not committed | Nobody translates a text twice, and changes from Weblate don't fail CI | New texts go in a `strings.xml`, and not in Xcode's own editor |
| 48 | Texts that only iOS has go in `iosApp/Translations`, in Android's format. Portuguese comes first | Weblate can translate them too, once Bloco adds the files | Most languages show these texts in English at first |
| 49 | iOS has the same languages as Android, Persian included | Same app on both platforms | Most of the app is in English in Persian for now |
| 50 | On iOS, the proxy only starts again 5 seconds after the app wakes up, for a background run or because someone opened it | Lets work from before iOS froze the app end first, which probably crashed it once in 46 runs | 5 of the 296 seconds of each run, a slower start when coming back to the app, and slower work can still crash it |
| 51 | On iOS, include statistics and settings in the device's normal backups, in iCloud or on a computer. Replaces decision 26 | Same as Android, with almost no code | The data leaves the device, and only comes back when the whole device is restored |
| 52 | Generate the iOS icon from Android's launcher icon and don't commit it | Both apps always have the same icon, with no copied images | Android's file has to keep its current structure: one path and one inset |
| 53 | With very large text, iOS statistics are a list, and the home screen's boxes are one per row. Replaces part of decision 42 | The person chose that size to be able to read | More scrolling, and a different layout from Android's |
| 54 | Screen readers call the main switch "Snowflake" | "Disabled, off" doesn't say what is off | What they say differs from the visible text, so Voice Control accepts both |
| 55 | Screen readers announce when the proxy starts and stops, but not each person who connects | It can stop because of a setting, with no other sign | None for people who don't use a screen reader |
| 56 | On iOS, switches stay next to their text at any text size | Same layout as Android and as with normal text | With very large text, long words can break in the middle |
| 57 | The macOS app is native SwiftUI, not the iPad app running on a Mac. Settles open question E | iOS background runs don't open apps on a Mac, and a native app can also be shared outside the App Store | Some Swift for each system, and one more set of images |
| 58 | On macOS, the proxy keeps running after the window closes, with an icon in the menu bar | Closest to Android, where a notification and a Quick Settings tile do this | People may not notice that it is still running |
| 59 | On macOS, "Run in the background" opens the app at login. Closing the window never stops the proxy | As on Android, where the setting makes the app start again by itself and closing the screen stops nothing | To stop helping, people have to turn Snowflake off or quit. macOS shows a message when the app adds itself to the login items |
| 60 | The macOS app lets the Mac sleep, and the proxy stops meanwhile | No surprises with battery or energy use | Helps fewer people than a Mac kept awake |
| 61 | macOS 15 or later, only on Apple silicon | The oldest that Swift export and Kotlin 2.5 support | Leaves out Intel Macs |
| 62 | The macOS menu bar icon is the snowflake of the iOS icon as a stencil | Matches the app and the other icons in the menu bar | macOS picks white or black, depending on the menu bar |
| 63 | On macOS, the Dock icon shows only while the window is open, and the menu has an option to never show it | An app that stays open doesn't take up space in the Dock | Harder to notice that the app is running |
| 64 | While Snowflake is off, the menu bar icon has a slash across the snowflake, with a wide gap around it. While it is on, it is the whole snowflake | People can see the state without opening the menu | It follows the switch. It doesn't show when Snowflake is on but its settings keep it stopped |
| 65 | The macOS app is shared as a `.dmg` in GitHub's releases, first without Apple's signature and as a pre-release, with a hash and an attestation | Free, and anyone can check where the file came from | macOS blocks the first launch until people allow it in System Settings |
| 66 | Bloco's Apple membership signs it later, if Bloco has one and agrees | People see that name when they open the app | Depends on Bloco |
| 67 | fastlane builds and packages the Apple apps, and GitHub Actions runs it | The iOS app will go to TestFlight, so both share one pipeline | One more tool than a script |
| 68 | Published releases are immutable | Nobody can replace a file that people already checked | A mistake needs a new version |
| 69 | Versions are tagged `macos-0.1`, and later `ios-0.1` when the owner is happy with the iOS app | They don't mix with Android's versions | Each app has its own numbers |
| 70 | Widgets read the app's own settings and statistics, with Swift code of their own | One place for the data. The shared Kotlin code takes too much of the memory that iOS gives widgets | That code depends on the format of the app's files. A test compares both. Replaced by decision 89 |
| 71 | Besides the widgets that only show the state, there are small and medium ones with a switch. Turning Snowflake on also opens the app | The proxy starts at once. iOS wouldn't let it run with the app closed | The app appears on the screen. Before iOS 18.2 it doesn't open |
| 72 | When Snowflake is on but not running, the widget says "Waiting to run" or "Open the app to help" | Honest: on iOS it is stopped most of the time | Differs from the home screen, until that text changes too |
| 73 | One setting, `APP_ID`, names the app, its widgets and the App Group | People who build with their own identifier change one value | One more setting in `project.yml` |
| 74 | Turning Snowflake on with the Control Center switch also opens the app, as with the widget's switch (decision 71) | The proxy starts at once. With the app closed, it would wait for the next background run | Android's tile doesn't open the app. Before iOS 18.2 the switch doesn't either |
| 75 | The switch only says "Enabled" or "Disabled" | Always true. iOS doesn't update a switch when the app closes, so it would say that a stopped proxy is running | Android's tile says more. On iOS, only the widgets do |
| 76 | Support the Shortcuts app in a separate change, with a short explanation in the settings | People can automate it, for example to turn on with the charger | Another screen section to translate |
| 77 | iOS says that the proxy runs with a normal notification, not a Live Activity | It can appear in a background run and go away after it, like Android's | Less visible than the Dynamic Island |
| 78 | iOS asks for permission when Snowflake is turned on with "Run in the background" | People see why it asks. Without asking, iOS hides the notification from the Lock Screen | One question the first time |
| 79 | The notification has no sound and doesn't turn the screen on | It can appear every half hour, also at night | Easy to miss |
| 80 | The Shortcuts action does the same as the switches: turning Snowflake on also opens the app | One behavior everywhere, and the proxy starts at once. People can turn off "Open When Run" in Shortcuts | iOS may ask to unlock the device first |
| 81 | The settings explain how to make an automation and open the Shortcuts app at the right place | Apple doesn't let apps create or suggest automations | People still have to choose the trigger and the action |
| 82 | The button uses an address that Apple doesn't document, `shortcuts://create-automation` | It saves people from looking for the right screen | It could stop working. The button would then only open the Shortcuts app |
| 83 | The Shortcuts action starts out set to on | Someone who only follows the steps in the settings gets what they expect | To turn Snowflake off, people have to change it |
| 84 | While Snowflake is on but stopped, the home screen's large text says that it is waiting, with the reason in a smaller line below, on every platform | Today it says "You're helping", which isn't true | On Android the app has to follow the network and the charger |
| 85 | The text names what is missing: internet, an unmetered network, a charger, or the last two | People know what to do | Five texts to translate |
| 86 | The colors and the drawing on the home screen don't change while waiting | In gray it could look like the switch didn't work | Only the text shows the difference |
| 87 | While waiting, the Mac's menu bar icon is half of the snowflake with macOS's hourglass on the right | The icon is often all that people see on a Mac | A small detail at that size |
| 88 | On Android, changing a rule while Snowflake is waiting applies at once | The text and the system agree on what is missing | Changes the Android app's behavior |
| 89 | The app saves a small copy of what the widgets show, and they only read that. Replaces decision 70 | Only the app changes this data. The widgets no longer depend on the format of its files, which go back to its private folder | The same data is in two places. The app has to save the copy at every change |
| 90 | On iOS and macOS, when the proxy fails to start, the app tries again after 30 seconds | Without it, the app stayed at "Starting…" until people closed it | Meanwhile the home screen says that it will start as soon as possible. On Android, WorkManager tries again later |
| 91 | On a Mac, opening a second copy of the app shows the first one and closes the new one | Two copies would run two proxies and overwrite each other's settings | Someone who opens a new version has to quit the old one first |
| 92 | On iOS and macOS, the about screen starts with the app's version | People can say which version they have when something goes wrong | Different from Android |
| 93 | On a Mac, "About Snowflake" and "Settings…" in the menus open the app's own screens | Same as the buttons in the window. macOS's own about panel has no questions and answers | The settings open over the main window, not in a window of their own as in most Mac apps |
| 94 | A "Proxy" menu turns Snowflake on and off, and so does the menu of the menu bar icon. Both say what will happen, such as "Turn On Snowflake". The Dock icon only brings the window to the front | One clear job for each: the Dock for the window, the menus for the proxy | No check mark shows if it is on. The icon does |
| 95 | The View menu has "Statistics" and the Help menu has "About" | macOS always shows both menus. View only had "Enter Full Screen", and Help had "Snowflake Help", but the app has no help book | Two ways to open the about screen |
| 96 | The iOS app tells Apple that it collects no data and tracks nobody | It sends nothing to us. People who connect through the proxy are not our users, and nothing about them is saved | To be checked again if the app ever sends error reports |
| 97 | The privacy file gives "checks for free space" (E174.1) as the reason for a function that SQLite uses to find the type of disk | Apple's list has no reason for that, and apps without one can be refused | Not exactly what happens. Apple may ask |
| 98 | Traffic counts 1000 bytes in a KB, on every platform | Snowflake divides by 1000, and the app multiplied by 1024, so it showed 2.4% too much | Days saved before keep the old numbers |
| 99 | On iOS and macOS, the app downloads the list of STUN servers before the proxy starts, when it is older than two days, and not when the app opens | Contacting the Tor Project can be a risk for people who never turn Snowflake on. It also works on a Mac that never sleeps | The proxy can start up to 5 seconds later. Android still downloads it when the app opens |
| 100 | GitHub Actions makes the macOS releases that are published. To try one sooner, a script makes it on the owner's Mac | Only GitHub can prove to others which code a release came from, and tests don't have to wait for its Macs | A public release can wait hours for a free Mac |
| 101 | The Mac's home notice only says that Snowflake keeps running with the window closed, and stops while the Mac sleeps | "Keep this app open to help the most" is true on iOS, but on a Mac an open window makes no difference | The notice no longer names the conditions that are on. The settings and the waiting text do |
| 102 | On a Mac without a battery, the settings don't show "Charging only" | It would never do anything there | The same app shows different settings on different Macs |
| 103 | The Mac app replaces Android's texts that don't fit a Mac, such as the one that only names WiFi | Many Macs use a cable, and "service" and "device battery" mean little there | Six more texts to translate. Until then, other languages show Android's, or English for the button |
| 105 | The widgets of the Mac app wait until Bloco's Apple account signs it | macOS doesn't let an app share data with its widgets without one, so nobody could use them | Until then, only the menu bar icon shows that Snowflake is running |
| 106 | The Mac has the same two widgets as iOS, with and without a switch, in small and medium | They look the same everywhere and share their code | They repeat part of what the menu bar icon does |
| 107 | On a Mac, turning Snowflake on with a switch outside the app doesn't open its window | The app keeps running without one, as on Android | Differs from iOS, where the app has to open (decisions 71 and 74) |
| 108 | From macOS 26, the switch can also go in Control Center | The code is almost the same as on iOS | macOS 15 doesn't have it. The menu bar icon already turns Snowflake on and off |
| 109 | Without an Apple account, the Mac app builds without widgets | Anyone can still build and test the project | The project has two ways to build the Mac app |

## Open

| | Question | Options | Needed by |
|---|---|---|---|
| D | What bundle identifier? | `io.github.aclima93.snowflake` as a placeholder, or another | Before registering with Apple |
| F | Can a GPL-3.0 app go on the App Store? | Needs an answer from Bloco and possibly other copyright holders | Before TestFlight or the App Store |
