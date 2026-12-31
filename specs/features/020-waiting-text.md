# 020: Say what Snowflake is waiting for

**Status:** ready for code. The owner made the decisions below

## Purpose

While Snowflake is on but its proxy is stopped, the home screen says "Snowflake is Active. You're helping bypass
censorship." That isn't true. It should say that Snowflake is waiting, and what for.

## Scope

- On Android, iOS, iPadOS and macOS, the home screen's large text changes while Snowflake is on and the proxy is
  stopped. A smaller line below it names what is missing: internet, an unmetered network, a charger, or the last two.
- It follows the network and the charger at once, and goes back to today's text when the proxy starts.
- While the proxy is starting, or before the app knows the state of the network, today's text stays. Otherwise the text
  would flash every time the app opens.
- One rule in the shared Kotlin code chooses the reason, for every platform.
- TalkBack and VoiceOver say the new text when the proxy stops for one of these reasons, instead of "Stopped".
- The new texts are in Android's `strings.xml`, in English and Portuguese. Other languages show English until people
  translate them.

Not in scope:

- The "Stopped" box below, which is already true.
- iOS's notice about keeping the app open. It says how to help the most, not what is happening now.
- The widgets, which already say "Waiting to run". They can't follow the network or the charger while the app is closed.
- Android's Quick Settings tile, which already says "Stopped".

## Texts

The large text says "Snowflake is Waiting." / "Snowflake em Espera." The reason goes below it, on its own line and two
text sizes smaller (16 instead of 24). While the proxy runs, "You're helping bypass censorship." goes below "Snowflake is
Active." in the same way. The text while Snowflake is off doesn't change.

| Missing | English | Portuguese |
|---|---|---|
| Internet | It needs an internet connection. | Precisa de ligação à internet. |
| An unmetered network | It needs an unmetered network like WiFi. | Precisa de uma rede ilimitada como o WiFi. |
| A charger | It needs a charger. | Precisa do carregador. |
| A charger and an unmetered network | It needs a charger and an unmetered network like WiFi. | Precisa do carregador e de uma rede ilimitada como o WiFi. |
| Nothing, but the system hasn't started it yet | It will start as soon as possible. | Vai arrancar assim que possível. |

"Unmetered network like WiFi" is how the settings already describe that rule. Only "Wi-Fi" would be wrong for a personal
hotspot, which is Wi-Fi but counts as metered. Without internet the text only asks for internet, even if the charger is
missing too.

## Android vs iOS

| | Android | iOS, iPadOS and macOS |
|---|---|---|
| Who applies the rules | The system, through WorkManager | The app, in `ProxyRunner` |
| Does the app know the network and the charger? | Not yet. It has to start following both. No new permission: WorkManager already adds the one for the network | Yes |
| Time between the rules being met and the proxy starting | The system decides, so "It will start as soon as possible." can stay for a while | At once, or a few seconds of "Starting…" |
| Changing a rule while waiting | The old rules stay until Snowflake is turned off and on, because `ConfigureWorkers` uses `KEEP`. Found by reading the code, not tested | Applies at once |

## Decisions

The owner made these. They are also in [decisions.md](../decisions.md).

- **84:** the large text, which is what is wrong today, says that Snowflake is waiting. The reason goes right below it,
  smaller, and not in a separate notice.
- **85:** there is one text for each reason, as above. A single "Snowflake is Waiting." would leave people guessing.
- **86:** the colors and the drawing don't change while waiting. They follow the switch, as today. In gray it could look
  like the switch didn't work.
- **87:** while waiting, the Mac's menu bar icon is the left half of the snowflake, with macOS's own hourglass in
  the space on the right. On a Mac the icon is often all that people see, and today it looks the same as when it is
  helping. macOS has no official symbol for waiting. We also compared a dimmed snowflake, a clock, an ellipsis and a
  pause sign.
- **88:** on Android, changing a rule while waiting applies at once. Otherwise the text can say that nothing is missing
  while the system still waits for the charger. A proxy that is running keeps today's behavior.

## Risks

- On Android the system applies its own rules, for example about battery use, that the app can't see. The app then says
  "It will start as soon as possible."
- The two sides can disagree for a moment, because Android's system and the app follow the network separately.

## Acceptance criteria

1. The home screen never says "You're helping" while Snowflake is on and the proxy is stopped, except while the app
   doesn't know the state of the network yet.
2. Unplugging the charger with "Charging only" on, or leaving Wi-Fi with "Unmetered network only" on, changes the text
   to the right reason. Undoing it brings today's text back once the proxy runs.
3. The text never asks for something that the settings don't require.
4. Tests in the shared code cover every combination of settings, network and charger.
5. The text fits on small phones and in the largest text size, in English and Portuguese.
6. Snapshots cover the new text on Android, iOS and macOS. The owner approves the images before they are committed.
7. Automated tests never join the Tor network.
