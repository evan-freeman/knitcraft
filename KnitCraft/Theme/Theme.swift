import SwiftUI
import UIKit

enum KnitTheme {
    static let accent = Color(uiColor: dynamicColor(light: 0xB85D43, dark: 0xD97E63))
    static let sage = Color(uiColor: dynamicColor(light: 0x5E7A66, dark: 0x7FA188))
    static let ochre = Color(uiColor: dynamicColor(light: 0xC78D3B, dark: 0xDBA758))
    static let plum = Color(uiColor: dynamicColor(light: 0x7A546E, dark: 0xA87C9A))
    static let slate = Color(uiColor: dynamicColor(light: 0x4E6070, dark: 0x8BA0B3))
    static let pageBackground = Color(.systemGroupedBackground)
    static let cardBackground = Color(.secondarySystemGroupedBackground)
    static let warmTint = Color(uiColor: dynamicColor(light: 0xFAF6F1, dark: 0x221E1B))
    static let subtleBorder = Color(uiColor: dynamicColor(light: 0xE6DDD2, dark: 0x3A332D))

    static let editorialTitle = Font.system(.title2, design: .serif).weight(.semibold)
    static let sectionHeader = Font.system(.headline, design: .rounded).weight(.semibold)
    static let counterDigits = Font.system(size: 56, weight: .bold, design: .rounded).monospacedDigit()
    static let compactCounterDigits = Font.system(.title, design: .rounded).weight(.bold).monospacedDigit()

    private static func dynamicColor(light: UInt32, dark: UInt32) -> UIColor {
        UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            let red = CGFloat((hex >> 16) & 0xFF) / 255.0
            let green = CGFloat((hex >> 8) & 0xFF) / 255.0
            let blue = CGFloat(hex & 0xFF) / 255.0
            return UIColor(red: red, green: green, blue: blue, alpha: 1.0)
        }
    }
}

struct KnitCardModifier: ViewModifier {
    var padding: CGFloat = 14
    var cornerRadius: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(KnitTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(KnitTheme.subtleBorder.opacity(0.65), lineWidth: 0.75)
            )
    }
}

extension View {
    func knitCard(padding: CGFloat = 14, cornerRadius: CGFloat = 16) -> some View {
        modifier(KnitCardModifier(padding: padding, cornerRadius: cornerRadius))
    }
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")
        guard cleaned.count == 6, let value = UInt64(cleaned, radix: 16) else {
            self = Color(red: 0.62, green: 0.58, blue: 0.54)
            return
        }
        let red = Double((value >> 16) & 0xFF) / 255.0
        let green = Double((value >> 8) & 0xFF) / 255.0
        let blue = Double(value & 0xFF) / 255.0
        self.init(red: red, green: green, blue: blue)
    }
}

enum HexValidator {
    static func isValidSixDigitHex(_ hex: String) -> Bool {
        let cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")
        guard cleaned.count == 6 else { return false }
        return cleaned.unicodeScalars.allSatisfy { scalar in
            (scalar.value >= 48 && scalar.value <= 57) ||
            (scalar.value >= 65 && scalar.value <= 70) ||
            (scalar.value >= 97 && scalar.value <= 102)
        }
    }
}
