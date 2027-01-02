import Shared
import SwiftUI

// Says when the proxy can run with the current settings
struct HomeNotice: View {
    let config: models.AppConfig?

    var body: some View {
        Label {
            text
        } icon: {
            Image(systemName: "info.circle")
        }
        .font(.app(14, relativeTo: .subheadline))
        .foregroundStyle(Theme.onNotice)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.notice, in: .rect(cornerRadius: 20))
    }
}
