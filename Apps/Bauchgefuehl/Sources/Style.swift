import SwiftUI
import PhotoCore

/// Grundstil „Trinota leicht“ (Projektstandard Design 23:25; vorher „Mutterpass“, entwuerfe/stile-neu.json).
/// Alle Farben, Schriften und Formen der App-eigenen Bildschirme kommen nur von hier,
/// damit ein Wechsel auf einen anderen Grundstil ohne Umbau der Abläufe geht.
enum Pass {
    // Projektstandard Design 23:25 (koordination/DESIGN_STANDARD.md): weiß/kühles Hellgrau, feine Karten, SF Pro,
    // eine eigene Akzentfarbe „Malve“. Namen der Werte bleiben, damit alle Bildschirme ohne Umbau folgen.
    static let ink = Color.dynamic(light: 0x111827, dark: 0xF3F4F6)
    static let mute = Color.dynamic(light: 0x6B7280, dark: 0x9CA3AF)
    static let rule = Color.dynamic(light: 0xECEDF0, dark: 0x2A2B31)
    /// Helle Tönung der Akzentfarbe (Flächen, Marken).
    static let blue = Color.dynamic(light: 0xF8EBF2, dark: 0x3A1F2E)
    /// Akzentfarbe Malve (Weiß darauf ca. 5,3:1).
    static let stamp = Color.dynamic(light: 0xB43E7C, dark: 0xE37DB0)
    static let paper = Color.dynamic(light: 0xFFFFFF, dark: 0x16171C)
    static let background = Color.dynamic(light: 0xF6F7F9, dark: 0x0B0B0F)
    static let tape = Color.dynamic(light: 0xF8EBF2, dark: 0x3A1F2E)

    // MARK: Schriften: SF Pro (Titel semibold), große Zahlen SF Pro Rounded leicht; wachsen mit der Systemschrift
    static func head(_ size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        .system(size: scaled(size, style), weight: .semibold)
    }
    static func number(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        .system(size: scaled(size, style), weight: .light, design: .rounded)
    }
    static func body(_ size: CGFloat = 16, bold: Bool = false, relativeTo style: Font.TextStyle = .body) -> Font {
        .system(size: scaled(size, style), weight: bold ? .semibold : .regular)
    }
    static var caption: Font { .system(size: scaled(13, .footnote), weight: .regular) }

    private static func scaled(_ size: CGFloat, _ style: Font.TextStyle) -> CGFloat {
        UIFontMetrics(forTextStyle: style.uiStyle).scaledValue(for: size)
    }

    static let corner: CGFloat = 20
}

extension Font.TextStyle {
    var uiStyle: UIFont.TextStyle {
        switch self {
        case .largeTitle: return .largeTitle
        case .title: return .title1
        case .title2: return .title2
        case .title3: return .title3
        case .headline: return .headline
        case .subheadline: return .subheadline
        case .callout: return .callout
        case .footnote: return .footnote
        case .caption: return .caption1
        case .caption2: return .caption2
        default: return .body
        }
    }
}

extension Color {
    static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(UIColor { trait in
            let hex = trait.userInterfaceStyle == .dark ? dark : light
            return UIColor(
                red: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1
            )
        })
    }
}

/// Feldname („BABY HEUTE“).
struct PassCaption: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text)
            .font(Pass.caption)
            .foregroundStyle(Pass.mute)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Kleine Marke als Pille in der Akzentfarbe (ersetzt den früheren Stempel; Standard 23:25 verbietet Stempel).
struct PassStamp: View {
    let text: String
    init(_ text: String, angle: Double = 0) { self.text = text }
    var body: some View {
        Text(text)
            .font(.system(size: 13, weight: .semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(Pass.stamp)
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(Pass.blue, in: Capsule())
    }
}

/// Tintenlinie (1,5 pt) oder Haarlinie.
struct PassRule: View {
    var strong = true
    var body: some View {
        Rectangle().fill(Pass.rule).frame(height: 1)
    }
}

/// Feine weiße Karte (Radius 20, sehr leichter Schatten), wie im Projektstandard.
struct PassField<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 8) { content }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Pass.paper, in: RoundedRectangle(cornerRadius: Pass.corner, style: .continuous))
            .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }
}

/// Markenzeichen: ruhige Linie über 40 Wochen mit den drei Dritteln und einem Punkt für heute (Blindtest v2: statt 40 Säulen).
struct GravidogramStrip: View {
    let week: Int
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { proxy in
                let w = proxy.size.width
                let x = w * CGFloat(min(max(week, 0), 40)) / 40
                ZStack(alignment: .leading) {
                    Capsule().fill(Pass.rule).frame(height: 6)
                    Capsule().fill(Pass.stamp).frame(width: max(x, 6), height: 6)
                    ForEach([13, 27], id: \.self) { k in
                        Rectangle().fill(Pass.paper).frame(width: 2, height: 6).offset(x: w * CGFloat(k) / 40 - 1)
                    }
                    Circle().fill(Pass.paper).frame(width: 18, height: 18)
                        .overlay(Circle().stroke(Pass.stamp, lineWidth: 4))
                        .offset(x: min(max(x - 9, 0), w - 18))
                }
                .frame(height: 18)
            }
            .frame(height: 18)
            HStack {
                Text(T("home.trimester.short", 1))
                Spacer()
                Text(T("home.trimester.short", 2))
                Spacer()
                Text(T("home.trimester.short", 3))
            }
            .font(Pass.caption)
            .foregroundStyle(Pass.mute)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("home.progress.a11y"))
        .accessibilityValue(T("week.title", week))
    }
}

/// Markenzeichen 2: Maßband mit der Länge des Babys (0–50 cm) statt Obst-Bild.
struct TapeMeasure: View {
    let lengthCm: Double
    var body: some View {
        Canvas { ctx, size in
            let inset: CGFloat = 4
            let step = (size.width - inset * 2) / 50
            ctx.fill(Path(CGRect(x: 0, y: 6, width: size.width, height: size.height - 10)), with: .color(Pass.tape))
            for c in 0...50 {
                let x = inset + CGFloat(c) * step
                let h: CGFloat = c % 10 == 0 ? 14 : (c % 5 == 0 ? 10 : 6)
                ctx.fill(Path(CGRect(x: x, y: 6, width: 1, height: h)), with: .color(Pass.mute.opacity(0.6)))
                if c % 10 == 0 {
                    ctx.draw(Text("\(c)").font(.system(size: 8, weight: .semibold)).foregroundColor(Pass.mute),
                             at: CGPoint(x: x + 6, y: size.height - 9))
                }
            }
            let mark = inset + CGFloat(min(max(lengthCm, 0), 50)) * step
            ctx.fill(Path(CGRect(x: inset, y: 2, width: mark - inset, height: 3)), with: .color(Pass.stamp))
            ctx.fill(Path(CGRect(x: mark - 1, y: 0, width: 3, height: size.height)), with: .color(Pass.stamp))
        }
        .frame(height: 34)
        .accessibilityHidden(true)
    }
}

/// Zeile mit feinem Symbol, Titel und Wert rechts (Blindtest v2: keine Nummern in Akzentfarbe).
struct PassRow: View {
    let symbol: String
    let title: String
    var value: String = ""
    init(number: String, title: String, value: String = "") { self.symbol = number; self.title = title; self.value = value }
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: symbol.count > 2 ? symbol : "arrow.right")
                .font(.system(size: 17, weight: .regular))
                .foregroundStyle(Pass.mute)
                .frame(width: 26)
            Text(title).font(Pass.body(16, bold: true)).foregroundStyle(Pass.ink)
            Spacer(minLength: 8)
            Text(value).font(Pass.body(14, relativeTo: .footnote)).foregroundStyle(Pass.mute).monospacedDigit()
            Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Pass.mute.opacity(0.5))
        }
        .padding(.vertical, 13)
        .contentShape(Rectangle())
    }
}
