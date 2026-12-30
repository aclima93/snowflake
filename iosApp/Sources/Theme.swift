import SwiftUI

// The colors the Android app gets from its Material theme
enum Theme {
    static let background = Color(light: 0xF5FAFB, dark: 0x000000)
    static let enabledBackground = Color(light: 0xF5EDDD, dark: 0x000000)
    static let primary = Color(light: 0x006972, dark: 0x81D3DE)
    static let enabledCard = Color(light: 0x9DF0FB, dark: 0x004F56)
    static let onEnabledCard = Color(light: 0x004F56, dark: 0x9DF0FB)
    static let disabledCard = Color(light: 0xE9EFF0, dark: 0x1B2121)
    static let cell = Color(light: 0xFFFFFF, dark: 0x090F10)
    static let text = Color(light: 0x171D1D, dark: 0xFFFFFF)
    static let notice = Color(light: 0xDAE4E6, dark: 0x3F484A)
    static let onNotice = Color(light: 0x3F484A, dark: 0xBEC8CA)

    // Only for colors, as on Android. Everything else changes at the usual speed
    static let enabledAnimation = Animation.easeInOut(duration: 1.5)
}

extension Font {
    // Grows with the text size chosen in Settings, like the system font
    static func app(_ size: CGFloat, relativeTo style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        .custom("Hepta Slab", size: size, relativeTo: style).weight(weight)
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double(hex >> 16 & 0xFF) / 255,
            green: Double(hex >> 8 & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

struct ScreenTitle: View {
    let title: LocalizedStringResource

    var body: some View {
        Text(title)
            .font(.app(20, relativeTo: .headline, weight: .semibold))
            .accessibilityAddTraits(.isHeader)
    }
}
