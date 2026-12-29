import Foundation

extension Int64 {
    func formattedAsBytes(_ locale: Locale) -> String {
        formatted(.byteCount(style: .file, spellsOutZero: false).locale(locale))
    }
}
