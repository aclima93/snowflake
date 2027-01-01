import Foundation
import Testing
@testable import Snowflake

struct TranslationTests {
    private static let languages = Bundle.main.localizations.filter { $0 != "Base" }

    @Test func hasAndroidsLanguages() {
        #expect(Set(Self.languages) == ["cs", "de", "en", "fa", "fr", "ja", "pt", "ro", "tr", "vi", "zh-Hans"])
    }

    @Test(arguments: ["pt-PT", "pt-BR"])
    func bothKindsOfPortugueseUseTheSameTranslation(language: String) {
        #expect(Bundle.preferredLocalizations(from: Self.languages, forPreferences: [language]) == ["pt"])
    }

    // A missing text would show its name, and a wrong placeholder would show a wrong value or crash
    @Test(arguments: languages)
    func hasEveryTextWithTheSamePlaceholders(language: String) throws {
        let english = try texts(in: "en")
        let translated = try texts(in: language)
        #expect(english.count > 40)
        for (name, text) in english {
            let translation = try #require(translated[name], "\(name) is missing")
            #expect(placeholders(in: translation) == placeholders(in: text), "\(name)")
        }
    }

    // Compares with the translation itself, so that a better one doesn't fail
    @Test(arguments: [
        ("ro", 1, "one"), ("ro", 3, "few"), ("ro", 20, "other"), ("pt", 1, "one"), ("pt", 5, "other")
    ])
    func pluralsFollowTheLanguage(language: String, count: Int, form: String) throws {
        let forms = try pluralForms(of: "settings_capacity_specific", in: language)
        #expect(Set(forms.values).count > 1)
        let translation = try #require(forms[form])
        #expect(help(count, in: language) == translation.replacing(/%(1\$)?lld/, with: "\(count)"))
    }

    private func help(_ count: Int, in language: String) -> String {
        var text = LocalizedStringResource.settingsCapacitySpecific(count)
        text.locale = Locale(identifier: language)
        return String(localized: text)
    }

    private func pluralForms(of name: String, in language: String) throws -> [String: String] {
        let content = try content(of: "stringsdict", in: language)
        let text = try #require(content[name] as? [String: Any])
        return try #require(text.values.compactMap { $0 as? [String: String] }.first)
    }

    private func content(of file: String, in language: String) throws -> [String: Any] {
        let url = try #require(Bundle.main.url(
            forResource: "Localizable", withExtension: file, subdirectory: nil, localization: language
        ))
        let content = try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil)
        return try #require(content as? [String: Any])
    }

    // Each text with all its plural forms
    private func texts(in language: String) throws -> [String: [String]] {
        var texts: [String: [String]] = [:]
        for file in ["strings", "stringsdict"] {
            for (name, value) in try content(of: file, in: language) {
                texts[name] = (value as? String).map { [$0] } ?? pluralForms(value)
            }
        }
        return texts
    }

    private func pluralForms(_ value: Any) -> [String] {
        guard let value = value as? [String: Any] else { return [] }
        return value.flatMap { key, value in
            if let text = value as? String {
                return ["zero", "one", "two", "few", "many", "other"].contains(key) ? [text] : []
            }
            return pluralForms(value)
        }
    }

    // A plural form can leave out its number, as in "only one person"
    private func placeholders(in forms: [String]) -> Set<[String]> {
        Set(forms.map { form in form.matches(of: /%(\d+\$)?(@|lld)/).map { String($0.output.0) }.sorted() })
            .subtracting([[]])
    }
}
