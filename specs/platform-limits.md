# Platform limits

What stops code or features from carrying over, split by who imposes the limit.
A limit is **confirmed** when we checked it in code, a binary or CI, **documented** when it comes from
official documentation, and **to test** when we expect it but have no proof.

## Kotlin Multiplatform limits

| Limit | Effect here | Status |
|---|---|---|
| `java.*` exists only on the JVM | `StatsStore`, `DayStats`, `LocalDateConverter` and `StatsViewModel` now use `kotlinx-datetime`. Deleting the database file stays in the Android app. `StatsScreen` converts dates back to `java.time`, to format them and to use them as list keys | Confirmed in code |
| Timber is an Android library | Shared code logs through two small functions, which call Timber on Android and `NSLog` on Apple platforms. | Confirmed in code |
| Room needs `suspend` DAO functions outside Android | `StatsDao.insertOrUpdate` was blocking and now suspends. Room also needs an `expect object` that it fills in for each platform | Documented by Room, works on the Mac |
| IPtProxy is a Java library on Android and an Objective-C framework on Apple platforms | Shared code uses it through an interface that each app implements | Confirmed in code |
| Room 2.8.5's driver for the system's SQLite does not link with Xcode 26.6 | It needs `sqlite3_load_extension`, which Apple's SQLite does not offer, on iOS or macOS. The driver with its own SQLite works | Confirmed on the Mac |
| Ktor 3.6.1's CIO engine has no TLS on native targets | It can't fetch the STUN list, which needs HTTPS. The Darwin engine fetched it with the shared code | Confirmed on the Mac |
| Jetpack supports macOS less than iOS: [tier 2, partly tested](https://developer.android.com/kotlin/multiplatform) | Room and DataStore are riskier on macOS | Documented |
| [Swift export](https://kotlinlang.org/docs/native-swift-export.html) is in Beta and needs Kotlin 2.5, iOS 18 and macOS 15 | Sets our minimum versions. The two export styles can't be linked into the same app | Documented |
| Kotlin can't smart cast a public property of a class from another module | `SettingsScreen` copies the capacity to a local variable first. This was the only place affected | Confirmed in CI |
| Compose treats classes from modules without its compiler as unstable | Screens that use moved models may redraw more often | To test |
| Swift export erases the type parameters of generic functions | `PublishFlow<E>()` reaches Swift without its event type. Keep generic code out of what Swift sees. `List`, `Set`, `Map` and our own generic classes are not tested yet | Confirmed in generated code |
| Swift classes can implement Kotlin interfaces | They have to extend `KotlinBase`, from the `KotlinRuntime` module. `@Throws` functions become Swift functions that throw | Tested in Swift |
| Swift export drops default arguments | Swift must pass all nine arguments of `SnowflakeConfig`, and can't read the Kotlin defaults. Create it in Kotlin instead | Confirmed in generated code |
| Swift export exports every `api` dependency, and its code for kotlinx.coroutines 1.11.0 does not compile | `shared` uses coroutines as an `implementation` dependency, so modules that use `PublishFlow` need their own coroutines dependency. The Android app gets it through its other libraries | Confirmed on the Mac |
| Swift export also exports every library whose types appear in public code, even as an `implementation` dependency | DataStore's generated Swift does not compile. `AppDataStore` and `FetchStunServers` are hidden from Swift with `@HiddenFromObjC`, so Kotlin has to create them | Confirmed on the Mac |
| `@HiddenFromObjC` does not work with Room | Room generates public subclasses without the annotation, and Kotlin rejects them. The database stays visible to Swift, and so does Room | Confirmed on the Mac |
| Swift export keeps the type of a `Flow` or `StateFlow`, but not of an `ImmutableList` | Swift can read a view model's state. The lists in `StatsViewModel` need a cast | Confirmed in generated code |
| On macOS, the shared library links only when Xcode removes unused code | Kotlin includes every function of the system's libraries, some of which the macOS SDK doesn't offer. iOS targets remove unused code by default, and the macOS target needs `DEAD_CODE_STRIPPING` | Confirmed on the Mac |
| Everything else in the moved models works from Swift | Data classes compare by value and keep `copy` with every argument, enums become Swift enums, and sealed interfaces can be used in a `switch` through `sealedType()` | Tested in Swift |
| Kotlin 2.5 [no longer treats values from Java as non-null after `==`](https://kotlinlang.org/docs/compatibility-guide-25.html) | `StatsStore.today()` needed an explicit null check. The only source change for the upgrade | Confirmed in CI |
| Kotlin 2.5.0 is [fully compatible up to Gradle 9.8.1](https://kotlinlang.org/docs/whatsnew25.html) | We use 9.9.2. Android, iOS and macOS all build and pass the shared test with this pair | No problem found in CI |
| Kotlin 2.5 [drops Intel Macs](https://kotlinlang.org/docs/whatsnew25.html), as a target and for building | A macOS app would be Apple silicon only, and so would every Mac that builds the iOS app | Documented |

## Apple limits

These would apply to an app written entirely in Swift too.

| Limit | Effect here | Status |
|---|---|---|
| [iOS suspends apps in the background](https://developer.apple.com/videos/play/wwdc2025/227/) by default | The proxy stops when the user leaves the app, until iOS starts a background task | Documented |
| Longer [background tasks](https://developer.apple.com/documentation/backgroundtasks/bgprocessingtask) run only while the device is idle. iOS picks the time, can interrupt them, and ends them when the user picks up the device | Feature 11 can run the proxy for some time, often at night, but not all day or on a schedule | Documented |
| iOS tries to run a background task within two days, and only if the app was used in the past week | People who enable Snowflake and forget the app stop helping | Documented in the iOS 26 SDK |
| The simulator does not support background tasks | Feature 11 needs a real iPhone or iPad to test | Documented in the iOS 26 SDK |
| [A VPN extension must not host a proxy server](https://developer.apple.com/documentation/technotes/tn3120-expected-use-cases-for-network-extension-packet-tunnel-providers) | Rules out the one kind of extension that can stay running | Documented |
| No WorkManager equivalent that enforces Wi-Fi and charging rules on a running proxy | The app watches network and power itself. The rules are shared Kotlin | Works in tests, not tried on a device yet |
| No battery optimisation exemption to request | The Android prompt has no iOS version | To test |
| An app can change its icon but not its name | The panic button's "Plants" disguise is only partly possible | To test |
| iOS and macOS read battery state through different APIs | Each app reads it in Swift and tells the shared code | Confirmed in code |
| On macOS, iOS background tasks [don't open an app that isn't running](https://developer.apple.com/forums/thread/807388) | The macOS app stays open and opens at login instead | Documented by Apple's support |
| iOS froze the app 0.3 seconds after the proxy stopped, when closing it | The app asks for more time, so the proxy always stops and widgets show it | Seen in the simulator |
| A Control Center switch runs the app for its action only. iOS froze it 0.1 to 0.2 seconds later | The switch can change the setting but not keep the proxy running | Seen in the simulator |
| iOS ignores a closed app's request to update a switch in Control Center that isn't on the screen | The switch shows only the setting, not what the proxy is doing | Seen in the simulator and its log |
| A [Live Activity](https://developer.apple.com/documentation/activitykit/displaying-live-data-with-live-activities) can't start in a background run, and lasts up to 8 hours | We use a normal notification instead | Documented |
| iOS limits how often a closed app can [update its widgets](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date) | During a background run, widgets update only when the proxy starts and stops | Documented |
| iOS gives widgets [little memory](https://developer.apple.com/forums/thread/713561), about 30 MB | Widgets can't use the shared Kotlin code, which takes 12 MB before drawing anything | Reported by developers. Our numbers are from the simulator |
| iOS closes a suspended app that [keeps a shared file locked](https://developer.apple.com/documentation/xcode/sigkill) | On iOS, the database doesn't use SQLite's write-ahead log, which would keep it locked | Documented |
| macOS only lets an app [share data with its widgets](https://developer.apple.com/documentation/xcode/accessing-app-group-containers) if an Apple account signed it | The Mac app can't have widgets while we sign it without one | Confirmed on the Mac |
| SwiftUI draws the same controls differently on a Mac | Switches become checkboxes, and forms and buttons change too. Screens need small adjustments to look like the iOS ones | Confirmed on the Mac |

## Limits on every platform

| Limit | Effect here | Status |
|---|---|---|
| IPtProxy 5.9.0 returns from `start()` before the proxy has started, on its own thread | Calling `stop()` in the first moments can crash the app, or do nothing and leave the proxy running. The window is very short. Android uses the same library | Confirmed in the library's code, crash seen in the iOS simulator |
| Snowflake counts its free places in one place for all starts, up to 2.15.5 | Work left from before a stop, which can take about 85 seconds to end, can crash the app after the next start. The apps wait 30 seconds before they start it again, which can't rule it out. [Known bug](https://gitlab.torproject.org/tpo/anti-censorship/pluggable-transports/snowflake/-/issues/40590), also reported for the Android app | Confirmed in the library's code. Probably seen once on an iPad |

## Not a limit: IPtProxy on macOS

Confirmed for 5.9.0, the version Android uses. The published binary contains macOS (arm64 and x86_64),
iOS device (arm64) and iOS simulator (arm64 and x86_64) builds, and matches the checksum in its Swift
package. The package requires iOS 15 or macOS 12. It has no Mac Catalyst build. It runs in the iOS
simulator, on an iPad and on macOS inside Apple's sandbox. On macOS we only tried it with local addresses.
