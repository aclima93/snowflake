import Shared
import SwiftUI

// Says when the proxy can run with the current settings
struct HomeNotice: View {
    let config: models.AppConfig?

    var body: some View {
        Label {
            Text("\(Text(whileOpen)) \(Text(whenClosed))")
        } icon: {
            Image(systemName: "info.circle")
        }
        .font(.app(14, relativeTo: .subheadline))
        .foregroundStyle(Theme.onNotice)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.notice, in: .rect(cornerRadius: 20))
    }

    var whileOpen: LocalizedStringResource {
        switch (config?.unmeteredOnly == true, config?.chargingOnly == true) {
        case (false, false): "Keep this app open to help the most."
        case (true, false): "Keep this app open on Wi-Fi to help the most."
        case (false, true): "Keep this app open while charging to help the most."
        case (true, true): "Keep this app open on Wi-Fi while charging to help the most."
        }
    }

    var whenClosed: LocalizedStringResource {
        config?.background == true
            ? "When it is closed, iOS decides when Snowflake can run."
            : "It stops when you close the app."
    }
}
