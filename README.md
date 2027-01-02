# <img src="assets/logo.svg" width="400" alt="Snowflake Volunteer"/>

App for [Tor Snowflake](https://snowflake.torproject.org) volunteers. It is available for Android, and this fork is
bringing it to iOS, iPadOS and macOS.

**Help people in censored countries access the Internet without restrictions.**

The badges, stores and releases below are those of the [original Android app](https://github.com/blocoio/snowflake).

[![check](https://github.com/blocoio/snowflake/actions/workflows/check.yml/badge.svg)](https://github.com/blocoio/snowflake/actions/workflows/check.yml)
<a href="https://hosted.weblate.org/engage/snowflake-volunteers/"><img src="https://hosted.weblate.org/widget/snowflake-volunteers/svg-badge.svg" alt="Translation status" /></a>
[![release](https://img.shields.io/github/v/release/blocoio/snowflake)](https://github.com/blocoio/snowflake/releases/latest)

<a href="https://play.google.com/store/apps/details?id=io.bloco.snowflake"><img src="assets/google_play.svg" alt="Get it on Google Play" height="60"/></a>
&nbsp;&nbsp;
<a href="https://f-droid.org/packages/io.bloco.snowflake"><img src="assets/fdroid.svg" alt="Get it on F-Droid" height="60"/></a>

## Platforms

Only the Android app can be downloaded today. To try the others, [build them](#build). The [specs](specs/overview.md)
explain the plan, the decisions and what each system can't do.

| | Android | iOS and iPadOS | macOS |
|---|---|---|---|
| **App** | ✅ Available | All of Android's screens, in development | The same screens, in development |
| **Where to get it** | ✅ [Google Play](https://play.google.com/store/apps/details?id=io.bloco.snowflake), [F-Droid](https://f-droid.org/packages/io.bloco.snowflake) and [GitHub releases](https://github.com/blocoio/snowflake/releases) | App Store, soon | GitHub releases and Homebrew, soon |
| **Minimum version** | Android 8.0 | 18 | 15, on Apple silicon |
| **Run a Snowflake proxy** | ✅ | ✅ | ✅ |
| **Keep running in the background** | ✅ | ✅ Only when iOS allows it, about 5 minutes every half hour on the first iPad tried | ✅ While the Mac is awake |
| **Limit how many people to help** | ✅ | ✅ | ✅ |
| **Run only on Wi-Fi or while charging** | ✅ | ✅ | ✅ While charging only on a Mac with a battery |
| **Statistics** | ✅ | ✅ | ✅ |
| **Settings and statistics included in device backups** | ✅ In the Google account's backup | ✅ In iCloud or computer backups | ✅ In backups such as Time Machine |
| **Translations** | ✅ | ✅ The same ones | ✅ The same ones |
| **See if it is running without opening the app** | ✅ With a notification | ✅ With a notification and widgets | ✅ As a menu bar icon |
| **Turn on and off without opening the app** | ✅ With a Quick Settings tile | ✅ With a widget, Control Center or the Shortcuts app. Turning it on opens the app | ✅ As a menu bar icon |
| **Panic button support** | ✅ | ❌ Not planned for the first version | ❌ Not planned for the first version |

## Screenshots

These are from Android. The other apps have the same screens.

| Home | Settings | Statistics | About |
|---|---|---|---|
| <img src="app/src/screenshotTestDefaultDebug/reference/io/bloco/snowflake/ui/ScreenSnapshotsKt/HomeRunning_light_d8fd8b44_0.png" height="400" alt="Home screen on Android"/> | <img src="app/src/screenshotTestDefaultDebug/reference/io/bloco/snowflake/ui/ScreenSnapshotsKt/Settings_light_d8fd8b44_0.png" height="400" alt="Settings on Android"/> | <img src="app/src/screenshotTestDefaultDebug/reference/io/bloco/snowflake/ui/ScreenSnapshotsKt/Stats_light_d8fd8b44_0.png" height="400" alt="Statistics on Android"/> | <img src="app/src/screenshotTestDefaultDebug/reference/io/bloco/snowflake/ui/ScreenSnapshotsKt/About_light_d8fd8b44_0.png" height="400" alt="About screen on Android"/> |

### iOS widgets

One widget shows if Snowflake is running and what it did today, on the Home Screen and the Lock Screen. The other also
has a switch.

<img src="iosApp/Tests/__Snapshots__/ScreenSnapshots/widgets.iOS26-iPhone-light.png" height="500" alt="Widgets that show the state and today's connections, in every size"/>&nbsp;&nbsp;<img src="iosApp/Tests/__Snapshots__/ScreenSnapshots/switchWidget.iOS26-iPhone-light.png" height="500" alt="Widgets with a switch, in small and medium"/>

### Quick buttons

They turn Snowflake on and off without looking for the app. On iOS, turning it on also opens the app.

| | Off | On |
|---|---|---|
| **Android**, in Quick Settings | <img src="assets/quick_android_off.png" height="70" alt="Android tile while Snowflake is off"/> | <img src="assets/quick_android_on.png" height="70" alt="Android tile while Snowflake is on"/> |
| **iOS**, in Control Center, on the Lock Screen or on the Action button | <img src="assets/quick_ios_off.png" height="70" alt="iOS button while Snowflake is off"/> | <img src="assets/quick_ios_on.png" height="70" alt="iOS button while Snowflake is on"/> |

### Mac menu bar

The icon stays in the menu bar while the app is open, even without a window. Its menu turns Snowflake on and off.

| Icon | Meaning |
|---|---|
| <img src="iosApp/Tests/Mac/__Snapshots__/MacSnapshots/menuBarIcons.on.png" height="40" alt="A snowflake"/> | Snowflake is on |
| <img src="iosApp/Tests/Mac/__Snapshots__/MacSnapshots/menuBarIcons.waiting.png" height="40" alt="Half a snowflake and an hourglass"/> | Snowflake is on, but waiting for something, such as an internet connection or a charger |
| <img src="iosApp/Tests/Mac/__Snapshots__/MacSnapshots/menuBarIcons.off.png" height="40" alt="A snowflake with a line across it"/> | Snowflake is off |

## What’s Snowflake?

Snowflake allows people to connect to the Tor network in places where Tor is blocked by routing
your connection through volunteer proxies located in uncensored countries.

Similar to VPNs, which help users bypass Internet censorship, Snowflake disguises your Internet
activity as though you’re making a video or voice call, making you less detectable to Internet
censors.

## Verifying GitHub releases

### Android

Android's APKs are also available attached to [GitHub releases](https://github.com/blocoio/snowflake/releases).
They are built from the corresponding git tag and signed by the developer. You can verify them with
[AppVerifier](https://github.com/soupslurpr/AppVerifier) or `apksigner verify --print-certs`:

```
io.bloco.snowflake
D4:75:4E:FF:DD:C6:12:BE:97:B2:D8:29:85:75:22:90:CB:D7:B2:01:A1:38:B5:B7:23:0E:36:55:D1:44:EB:F5
```

### iOS and iPadOS

TODO: these apps won't be in GitHub releases. They will come from the App Store, where Apple checks and signs them.

### macOS

TODO: there is no published release yet. When there is one, its `.dmg` will have two checks, and its page will explain them:

- `gh attestation verify` confirms that GitHub built the file from the code in this repository.
- The SHA-256 on the page confirms that the download is the file in the release.

Apple hasn't checked the app yet, so macOS will block it the first time it opens.

## Build

| Folder | What it has |
|---|---|
| [`app`](app) | The Android app |
| [`iosApp`](iosApp) | The iOS and macOS apps |
| [`shared`](shared) | The Kotlin code that all of them use |
| [`scripts`](scripts) | Commands to build and open each app |
| [`specs`](specs/overview.md) | The plan, one document per feature, and the decisions |

These scripts build an app and open it. Each explains its options with `--help`, and `--build-only` doesn't open the app:

| Command | What it opens |
|---|---|
| `bash scripts/android.sh` | The Android app, on the connected phone or an emulator |
| `bash scripts/ios.sh` | The iOS app, in a simulator |
| `bash scripts/macos.sh` | The macOS app |

All need JDK 25 and the Android SDK. If the SDK isn't where Android Studio puts it, set its path in `ANDROID_HOME` or in
`local.properties`. The iOS and macOS apps also need an Apple silicon Mac with Xcode and
[XcodeGen](https://github.com/yonaskolb/XcodeGen).

To test the Android app and the shared code:

```sh
./gradlew :shared:testAndroidHostTest :app:testDebugUnitTest
```

The Android snapshot tests compare images recorded in CI, so a few pixels can differ on other computers.

For iOS and macOS, see the [README in `iosApp`](iosApp/README.md).

## Contribute

### Bugs & Ideas

For the Android app, create a [new issue](https://github.com/blocoio/snowflake/issues/new) in the original repository
with your bug reports and ideas.

### Translations

Help us translate the app! We're using [Weblate](https://hosted.weblate.org/projects/snowflake-volunteers/)
to manage the translations. If you can't find your language there, feel free to add it.
The iOS and macOS apps use the same translations. The few texts that only they have are in
[`iosApp/Translations`](iosApp/Translations), and aren't on Weblate yet.

## Panic Kit Support

The Android app responds to "Panic Button" apps such as [Ripple](https://github.com/guardianproject/ripple).
If the panic button is triggered, the app will delete all data, reset user preferences, and hide
itself as an app called "Plants" 🪴. If you open that Plants app, the app's name and icon will be
restored.

## License

[GNU General Public License v3.0](LICENSE)
