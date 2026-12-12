import SwiftUI
import CoreText

/// Tokens taken from the WalletWise Figma file (Services/electricity, node 3863:8993).
enum WW {
    // Colours
    static let background = Color.white                 // surface/background
    static let foreground = Color(hex: 0x262626)        // text&icons/foreground
    static let muted = Color(hex: 0x737373)             // text&icons/muted
    static let borderLight = Color(hex: 0xF5F5F5)       // border/light
    static let overlay = Color(hex: 0xF5F5F5)           // surface/overlay, surface/muted
    static let primary = Color(hex: 0x5A27CC)           // base/primary-color

    // Fonts (bundled variable fonts, weight set on the wght axis)
    static func inter(_ size: CGFloat, weight: CGFloat = 400) -> Font {
        variable("Inter-Regular", size: size, weight: weight)
    }

    static func geist(_ size: CGFloat, weight: CGFloat = 400) -> Font {
        variable("Geist-Regular", size: size, weight: weight)
    }

    private static func variable(_ postScriptName: String, size: CGFloat, weight: CGFloat) -> Font {
        let wghtAxis = 0x77676874 // 'wght'
        let descriptor = UIFontDescriptor(fontAttributes: [
            .name: postScriptName,
            UIFontDescriptor.AttributeName(rawValue: kCTFontVariationAttribute as String): [wghtAxis: weight],
        ])
        return Font(UIFont(descriptor: descriptor, size: size) as CTFont)
    }

    /// Display face for the 2026 Wrap headline ("Top 20 %"), Figma style Unbounded Black (900).
    static func unbounded(_ size: CGFloat, weight: CGFloat = 900) -> Font {
        variable("Unbounded-Regular", size: size, weight: weight)
    }

    static func registerFonts() {
        for name in ["Inter", "Geist", "Unbounded"] {
            guard let url = Bundle.main.url(forResource: name, withExtension: "ttf") else { continue }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}
