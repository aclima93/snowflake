import SwiftUI

struct AboutScreen: View {
    let close: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    AboutAnswer(question: .aboutTitle1, answer: .aboutText1)
                    AboutAnswer(question: .aboutTitle2, answer: .aboutText2)
                    AboutAnswer(question: .aboutTitle3, answer: .aboutText3)
                    AboutAnswer(question: .aboutTitle4, answer: .aboutText4)
                    AboutAnswer(question: .aboutTitle5, answer: .aboutText5)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
            }
            .background(Theme.background)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.close, systemImage: "xmark", action: close)
                }
                ToolbarItem(placement: .principal) {
                    Text(.about)
                        .font(.app(20, relativeTo: .headline, weight: .semibold))
                        .accessibilityAddTraits(.isHeader)
                }
            }
        }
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
