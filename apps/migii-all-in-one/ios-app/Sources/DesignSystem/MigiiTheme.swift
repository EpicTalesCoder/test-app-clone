// Evidence: Migii TOEIC® Mach-O hex tokens (#1C7A6C, #48BCAA, #72E4D1, #DEF3F0, #E4EDEA, #04110F, #06201C, #132724, #1B322E, #F7A033, #D33A49)
// Evidence: Migii TOPIK SVG palette (#4DB5AC, #3573BE, #E25B58, #FCB424) & Bundled Fonts (SVN-AVO, Play-Bold, MigiiSerif-Bold)
// Port of ColorHelper / SwiftTheme / setting_font_size_cell

import SwiftUI
import UIKit

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch cleaned.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 28, 122, 108)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

enum MigiiColors {
    // Shared Migii primary brand tokens
    static let primaryTeal = Color(hex: "#1C7A6C")
    static let primaryMint = Color(hex: "#48BCAA")
    static let brightCyan = Color(hex: "#72E4D1")
    static let softMint = Color(hex: "#DEF3F0")
    static let softTint = Color(hex: "#E4EDEA")
    static let paleMint = Color(hex: "#E4F1EE")

    // OLED Dark Mode tokens (iPhone XS Max 6.5" Super Retina OLED)
    static let darkCanvas = Color(hex: "#04110F")
    static let darkCard = Color(hex: "#06201C")
    static let darkSurface = Color(hex: "#10201E")
    static let darkElevated = Color(hex: "#132724")
    static let darkBorder = Color(hex: "#1B322E")
    static let darkSelected = Color(hex: "#1D423C")

    // Light Mode surfaces
    static let lightCanvas = Color(hex: "#F4F8F7")
    static let lightCard = Color.white
    static let lightBorder = Color(hex: "#D9E7E4")

    // Semantic Status
    static let warningAmber = Color(hex: "#F7A033")
    static let warningDark = Color(hex: "#A85600")
    static let errorRed = Color(hex: "#D33A49")
    static let errorSoft = Color(hex: "#F9E3E6")
    static let errorLight = Color(hex: "#F0626E")

    // TOPIK Flutter accent tokens
    static let topikAqua = Color(hex: "#4DB5AC")
    static let topikBlue = Color(hex: "#3573BE")
    static let topikCoral = Color(hex: "#E25B58")
    static let topikGold = Color(hex: "#FCB424")

    static func canvas(for scheme: ColorScheme) -> Color {
        scheme == .dark ? darkCanvas : lightCanvas
    }

    static func card(for scheme: ColorScheme) -> Color {
        scheme == .dark ? darkCard : lightCard
    }

    static func elevated(for scheme: ColorScheme) -> Color {
        scheme == .dark ? darkElevated : paleMint
    }

    static func border(for scheme: ColorScheme) -> Color {
        scheme == .dark ? darkBorder : lightBorder
    }

    static func primaryText(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: "#E4F1EE") : Color(hex: "#10201E")
    }

    static func secondaryText(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: "#9BB8B2") : Color(hex: "#506762")
    }
}

enum MigiiFont {
    // Evidence: Info.plist UIAppFonts -> SVN-AVO.TTF, SVN-AVO-BOLD.TTF, SVN-AVO-ITALIC.TTF, Play-Bold.ttf, MigiiSerif-Bold.ttf
    static func regular(_ size: CGFloat, scale: Double = 1.0) -> Font {
        let scaled = size * CGFloat(scale)
        if UIFont(name: "SVN-Avo", size: scaled) != nil {
            return .custom("SVN-Avo", size: scaled)
        }
        return .system(size: scaled, weight: .regular, design: .rounded)
    }

    static func bold(_ size: CGFloat, scale: Double = 1.0) -> Font {
        let scaled = size * CGFloat(scale)
        if UIFont(name: "SVN-Avo-Bold", size: scaled) != nil {
            return .custom("SVN-Avo-Bold", size: scaled)
        }
        return .system(size: scaled, weight: .bold, design: .rounded)
    }

    static func italic(_ size: CGFloat, scale: Double = 1.0) -> Font {
        let scaled = size * CGFloat(scale)
        if UIFont(name: "SVN-Avo-Italic", size: scaled) != nil {
            return .custom("SVN-Avo-Italic", size: scaled)
        }
        return .system(size: scaled, weight: .regular).italic()
    }

    static func numeric(_ size: CGFloat, scale: Double = 1.0) -> Font {
        let scaled = size * CGFloat(scale)
        if UIFont(name: "Play-Bold", size: scaled) != nil {
            return .custom("Play-Bold", size: scaled)
        }
        return .system(size: scaled, weight: .bold, design: .rounded)
    }

    static func serif(_ size: CGFloat, scale: Double = 1.0) -> Font {
        let scaled = size * CGFloat(scale)
        if UIFont(name: "MigiiSerif-Bold", size: scaled) != nil {
            return .custom("MigiiSerif-Bold", size: scaled)
        }
        return .system(size: scaled, weight: .bold, design: .serif)
    }
}

enum MigiiHaptics {
    // Port of iOS 16 UIImpactFeedbackGenerator / UINotificationFeedbackGenerator
    static func tap() {
        let gen = UIImpactFeedbackGenerator(style: .light)
        gen.impactOccurred()
    }

    static func success() {
        let gen = UINotificationFeedbackGenerator()
        gen.notificationOccurred(.success)
    }

    static func error() {
        let gen = UINotificationFeedbackGenerator()
        gen.notificationOccurred(.error)
    }
}

enum HTMLTextCleaner {
    static func plainText(from raw: String) -> String {
        var text = raw
            .replacingOccurrences(of: "<br\\s*/?>", with: "\n", options: .regularExpression)
            .replacingOccurrences(of: "</p>", with: "\n", options: .caseInsensitive)
            .replacingOccurrences(of: "</li>", with: "\n", options: .caseInsensitive)
            .replacingOccurrences(of: "<li[^>]*>", with: "• ", options: .regularExpression)
        text = text.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
        text = text
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&lt;", with: "<")
            .replacingOccurrences(of: "&gt;", with: ">")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "\\n{3,}", with: "\n\n", options: .regularExpression)
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func markdownAttributed(_ raw: String) -> AttributedString {
        let cleaned = plainText(from: raw)
        if let attr = try? AttributedString(markdown: cleaned, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)) {
            return attr
        }
        return AttributedString(cleaned)
    }
}

struct MigiiCard<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    var padding: CGFloat = 14
    var cornerRadius: CGFloat = 16
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .background(MigiiColors.card(for: scheme))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(MigiiColors.border(for: scheme), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

struct MigiiPillBadge: View {
    let text: String
    var color: Color = MigiiColors.primaryTeal
    var foreground: Color = .white

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold, design: .rounded))
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(color)
            .foregroundColor(foreground)
            .clipShape(Capsule())
    }
}

struct MigiiProgressRing: View {
    let progress: Double
    let tint: Color
    var lineWidth: CGFloat = 8
    var size: CGFloat = 64
    var centerLabel: String?

    var body: some View {
        ZStack {
            Circle()
                .stroke(tint.opacity(0.18), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(min(max(progress, 0), 1)))
                .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.45), value: progress)
            if let centerLabel = centerLabel {
                Text(centerLabel)
                    .font(MigiiFont.numeric(size * 0.24))
                    .foregroundColor(tint)
            }
        }
        .frame(width: size, height: size)
    }
}

struct MigiiPrimaryButton: View {
    let title: String
    var icon: String? = nil
    var tint: Color = MigiiColors.primaryTeal
    var isDisabled: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: {
            MigiiHaptics.tap()
            action()
        }) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 15, weight: .semibold))
                }
                Text(title)
                    .font(MigiiFont.bold(15))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(isDisabled ? Color.gray.opacity(0.35) : tint)
            .foregroundColor(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .disabled(isDisabled)
    }
}
