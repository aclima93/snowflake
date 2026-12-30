# 012: Backups on iOS

**Status:** in development. The owner settled its decision (51)

## Purpose

Keep a person's statistics and settings when they restore a device or move to a new one, as on Android.

## Scope

- Stop excluding the app's data folder from backups. iOS then adds it to iCloud Backup, and to backups made with a
  computer, without any other code.
- Everything in the folder is included: statistics, settings and the last list of STUN servers.

Not in scope: syncing between devices through iCloud, an export button, and any change to Android.

## Android vs iOS

| | Android | iOS and iPadOS |
|---|---|---|
| Who makes the backup | Android, to the Google account | iOS, to iCloud or a computer |
| What is included | Statistics and settings | Same |
| How to turn it off | For all apps, in the system settings | For all apps or only this one, in the iCloud settings |
| When the data comes back | When the app is installed again, or on a new device | Only when the whole device is restored from a backup |

## Risks

- The setting that turns Snowflake on is included too. On a restored device, the proxy starts when someone first opens
  the app, as on Android.
- The data leaves the device. Apple can read iCloud backups unless the person turned on Advanced Data Protection, and
  backups on a computer are only encrypted if the person chose so. The data has daily numbers of connections and
  traffic, and nothing about the people who were helped.
- Test versions installed before this change keep their folder out of backups until the app is deleted. The app was
  never released, so there is no code for this.

## Acceptance criteria

1. The data folder is not marked as excluded from backups.
2. Preferences and statistics are still saved in the same place.
3. A device restored from a backup shows the same statistics and settings. This needs a real device.
