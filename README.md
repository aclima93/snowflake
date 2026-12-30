# <img src="assets/logo.svg" width="400" alt="Snowflake Volunteer"/>

Android app for [Tor Snowflake](https://snowflake.torproject.org) volunteers.

**Help people in censored countries access the Internet without restrictions.**

[![check](https://github.com/blocoio/snowflake/actions/workflows/check.yml/badge.svg)](https://github.com/blocoio/snowflake/actions/workflows/check.yml)
<a href="https://hosted.weblate.org/engage/snowflake-volunteers/"><img src="https://hosted.weblate.org/widget/snowflake-volunteers/svg-badge.svg" alt="Translation status" /></a>
[![release](https://img.shields.io/github/v/release/blocoio/snowflake)](https://github.com/blocoio/snowflake/releases/latest)

<a href="https://play.google.com/store/apps/details?id=io.bloco.snowflake"><img src="assets/google_play.svg" alt="Get it on Google Play" height="60"/></a>
&nbsp;&nbsp;
<a href="https://f-droid.org/packages/io.bloco.snowflake"><img src="assets/fdroid.svg" alt="Get it on F-Droid" height="60"/></a>

## Platforms

This fork is bringing the Android app to iOS and iPadOS, and then to macOS. Only the
Android app is usable today. The [specs](specs/overview.md) explain the plan.

| | Android | iOS and iPadOS | macOS |
|---|---|---|---|
| App | Available | All of Android's screens, in development | [Planned](specs/features/010-macos-app.md) |
| Minimum version | Android 8.0 | 18 | 15, on Apple silicon |
| Run a Snowflake proxy | Yes | Yes | Not started |
| Keep running in the background | Yes | Only when iOS allows it, about 5 minutes every half hour on the first iPad tried | Planned, while the Mac is awake |
| Limit how many people to help | Yes | Yes | Not started |
| Run only on Wi-Fi or while charging | Yes | Yes | Not started |
| Statistics | Yes | Yes | Not started |
| Settings and statistics included in device backups | Yes, in the Google account's backup | Yes, in iCloud or computer backups | Planned, in backups such as Time Machine |
| Translations | Yes | Yes, the same ones | Not started |
| Quick Settings tile | Yes | Not planned for the first version | Planned, as a menu bar icon |
| Panic button support | Yes | Not planned for the first version | Not planned for the first version |

## Screenshots

<img src="assets/screenshot_home.png" height="500" alt="Home screen"/><img src="assets/screenshot_about.png" height="500" alt="About screen"/><img src="assets/screenshot_settings.png" height="500" alt="Settings screen"/>

## What’s Snowflake?

Snowflake allows people to connect to the Tor network in places where Tor is blocked by routing
your connection through volunteer proxies located in uncensored countries.

Similar to VPNs, which help users bypass Internet censorship, Snowflake disguises your Internet
activity as though you’re making a video or voice call, making you less detectable to Internet
censors.

## Verifying GitHub releases

App APKs are also available attached to [GitHub releases](https://github.com/blocoio/snowflake/releases).
They are built from the corresponding git tag and signed by the developer. You can verify them with
[AppVerifier](https://github.com/soupslurpr/AppVerifier) or `apksigner verify --print-certs`:

```
io.bloco.snowflake
D4:75:4E:FF:DD:C6:12:BE:97:B2:D8:29:85:75:22:90:CB:D7:B2:01:A1:38:B5:B7:23:0E:36:55:D1:44:EB:F5
```

## Contribute

### Bugs & Ideas

Create a [new issue](https://github.com/blocoio/snowflake/issues/new) here in this repository with
your bug reports and ideas for the app.

### Translations

Help us translate the app! We're using [Weblate](https://hosted.weblate.org/projects/snowflake-volunteers/)
to manage the translations. If you can't find your language there, feel free to add it.

## Panic Kit Support

This app responds to "Panic Button" apps such as [Ripple](https://github.com/guardianproject/ripple).
If the panic button is triggered, the app will delete all data, reset user preferences, and hide
itself has an app called "Plants" 🪴. If you open that Plants app, the app's name and icon will be
restored.
