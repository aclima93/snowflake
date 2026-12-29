import Shared
import SwiftUI

// Says when the proxy can run with the current settings
struct HomeNotice: View {
    let config: models.AppConfig?

    var body: some View {
        Label {
            Text(whileOpen) + Text(verbatim: " ") + Text(whenClosed)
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
        case (false, false): .homeNoticeOpen
        case (true, false): .homeNoticeOpenWifi
        case (false, true): .homeNoticeOpenCharging
        case (true, true): .homeNoticeOpenWifiCharging
        }
    }

    var whenClosed: LocalizedStringResource {
        config?.background == true
            ? .homeNoticeClosedBackground
            : .homeNoticeClosedStops
    }
}
