import SwiftUI

struct AboutScreen: View {
    // Snapshots use a fixed one, so they stay the same in a new version
    var version = Bundle.main.version
    let close: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 40) {
                Text(.aboutVersion(version))
                    .font(.app(14, relativeTo: .subheadline))
                    .foregroundStyle(Theme.text)
                    .textSelection(.enabled)
                VStack(alignment: .leading, spacing: 20) {
                    AboutAnswer(question: .aboutTitle1, answer: .aboutText1)
                    AboutAnswer(question: .aboutTitle2, answer: .aboutText2)
                    AboutAnswer(question: .aboutTitle3, answer: .aboutText3)
                    AboutAnswer(question: .aboutTitle4, answer: .censorshipAnswer)
                    AboutAnswer(question: .aboutTitle5, answer: .aboutText5)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding([.horizontal, .bottom], 16)
        }
        .background(Theme.background)
        .titleBar(.about, close: close)
        .tint(Theme.primary)
    }
}

private struct AboutAnswer: View {
    let question: LocalizedStringResource
    let answer: LocalizedStringResource

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(question)
                .font(.app(16, relativeTo: .headline, weight: .semibold))
                .accessibilityAddTraits(.isHeader)
            Text(AttributedString.withLinks(answer))
                .font(.app(14, relativeTo: .subheadline))
        }
        .foregroundStyle(Theme.text)
        .textSelection(.enabled)
    }
}

extension Bundle {
    var version: String { infoDictionary?["CFBundleShortVersionString"] as? String ?? "" }
}

extension AttributedString {
    // Web addresses in the text become links
    static func withLinks(_ resource: LocalizedStringResource) -> AttributedString {
        var text = AttributedString(localized: resource)
        for run in text.runs where run.link != nil {
            text[run.range].underlineStyle = .single
        }
        return text
    }
}
