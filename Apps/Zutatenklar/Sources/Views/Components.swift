import SwiftUI
import PhotoCore

extension Verdict {
    /// Ampelfarben, je Ansicht eigens gewählt, damit sie auch als Text mindestens 4,5:1 erreichen (Leitfaden Nr. 27);
    /// immer zusammen mit Zeichen und Wort (nie nur Farbe).
    var color: Color {
        switch self {
        case .fits: return .zkDynamic(light: 0x1E7A45, dark: 0x5CC98A)
        case .unclear: return .zkDynamic(light: 0x8F5D00, dark: 0xF0B43C)
        case .conflicts: return .zkDynamic(light: 0xB3261E, dark: 0xFF7A6E)
        }
    }
}

extension Color {
    static func zkDynamic(light: UInt32, dark: UInt32) -> Color {
        func ui(_ hex: UInt32) -> UIColor {
            UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                    blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        }
        return Color(UIColor { $0.userInterfaceStyle == .dark ? ui(dark) : ui(light) })
    }
}

/// Stufe als Zeichen + Wort; der günstige Fall heißt „nichts Fragliches“, nie pauschal „passt“ (A12).
struct VerdictMark: View {
    @Environment(\.theme) private var theme
    let verdict: Verdict
    var compact = false

    var body: some View {
        Label {
            Text(verdict.word)
        } icon: {
            Image(systemName: verdict.symbol)
        }
        .font(theme.font(compact ? .caption : .subheadline, weight: .semibold))
        .foregroundStyle(verdict.color)
        .padding(.horizontal, compact ? 8 : 10)
        .padding(.vertical, compact ? 3 : 5)
        .background(verdict.color.opacity(0.12), in: Capsule())
        .accessibilityElement(children: .combine)
    }
}

extension CheckStatus {
    var color: Color { tone.color }
}

/// Zustand eines Produkts als Zeichen + Wort (Listen); gleiches Wort wie die Gruppen-Überschrift (A12).
struct StatusMark: View {
    @Environment(\.theme) private var theme
    let status: CheckStatus

    var body: some View {
        Label { Text(status.word) } icon: { Image(systemName: status.symbol) }
            .font(theme.font(.caption, weight: .semibold))
            .foregroundStyle(status.color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(status.color.opacity(0.12), in: Capsule())
            .accessibilityElement(children: .combine)
    }
}

/// Einstufung je Ernährungsweise (Lexikon-Liste): Zeichen + ausgeschriebenes Wort + Farbe, nie nur ein Buchstabe, nie pauschal „passt“.
struct DietDot: View {
    @Environment(\.theme) private var theme
    let diet: Diet
    let verdict: Verdict
    var showsDiet = false

    var body: some View {
        Label {
            Text(showsDiet ? "\(diet.title): \(verdict.word)" : verdict.word)
        } icon: {
            Image(systemName: verdict.symbol)
        }
        .font(theme.font(.caption, weight: .semibold))
        .foregroundStyle(verdict.color)
        .padding(.horizontal, 7)
        .padding(.vertical, 2)
        .background(verdict.color.opacity(0.12), in: Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(diet.title): \(verdict.word)")
    }
}

/// Zeile "Siegel gesehen" (P5): nie eine eigene Bestätigung.
struct SealRow: View {
    @Environment(\.theme) private var theme
    let seal: Seal

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "seal").foregroundStyle(theme.accentSecondary)
            VStack(alignment: .leading, spacing: 2) {
                Text(T("seal.seen", seal.label)).font(theme.font(.subheadline, weight: .semibold))
                Text(T("seal.hint")).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
        }
    }
}

/// Lesbarkeit als Sicherheitsstufe (A7).
struct ReadabilityPill: View {
    let readable: Readability

    var body: some View {
        switch readable {
        case .full: InfoPill(T("readable.full"), systemImage: "text.badge.checkmark", tint: Verdict.fits.color)
        case .partial: InfoPill(T("readable.partial"), systemImage: "text.badge.xmark", tint: Verdict.unclear.color)
        case .unreadable: InfoPill(T("readable.unreadable"), systemImage: "eye.slash", tint: Verdict.conflicts.color)
        }
    }
}

/// Vorschaubild eines geprüften Produkts.
struct ProductThumb: View {
    @Environment(\.theme) private var theme
    let data: Data?
    let status: CheckStatus
    var size: CGFloat = 52

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Group {
                if let data, let image = UIImage(data: data) {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    ZStack {
                        theme.accent.opacity(0.12)
                        Image(systemName: "text.viewfinder").foregroundStyle(theme.accent)
                    }
                }
            }
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            Image(systemName: status.symbol)
                .font(.footnote)
                .foregroundStyle(.white, status.color)
                .background(Circle().fill(Color(uiColor: .systemBackground)).padding(1))
                .offset(x: 4, y: 4)
        }
        .accessibilityHidden(true)
    }
}
