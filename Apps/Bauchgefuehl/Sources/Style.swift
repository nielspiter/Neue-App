import SwiftUI
import PhotoCore

/// Grundstil „Mutterpass“ (entwuerfe/stile-neu.json, Platz 1 nach SOLL.md cznay1 Nachträge 16:30–18:15).
/// Alle Farben, Schriften und Formen der App-eigenen Bildschirme kommen nur von hier,
/// damit ein Wechsel auf einen anderen Grundstil ohne Umbau der Abläufe geht.
enum Pass {
    // MARK: Farben (hell/dunkel)
    static let ink = Color.dynamic(light: 0x17324F, dark: 0xE6EDF3)
    static let mute = Color.dynamic(light: 0x4A5D70, dark: 0x9FB0C0)
    static let rule = Color.dynamic(light: 0xC5D2DC, dark: 0x2C3B49)
    static let blue = Color.dynamic(light: 0x8FB3CF, dark: 0x5E86A6)
    static let stamp = Color.dynamic(light: 0xD9533A, dark: 0xF07A5E)
    static let paper = Color.dynamic(light: 0xFBFCFD, dark: 0x16212C)
    static let background = Color.dynamic(light: 0xF1F4F6, dark: 0x0E161E)
    static let tape = Color.dynamic(light: 0xF5E6B8, dark: 0x5A5236)

    // MARK: Schriften (Bricolage Grotesque für Titel und Zahlen, Atkinson Hyperlegible für Text), wachsen mit der Systemschrift
    static func head(_ size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        .custom("BricolageGrotesque-ExtraBold", size: size, relativeTo: style)
    }
    static func body(_ size: CGFloat = 16, bold: Bool = false, relativeTo style: Font.TextStyle = .body) -> Font {
        .custom(bold ? "AtkinsonHyperlegible-Bold" : "AtkinsonHyperlegible-Regular", size: size, relativeTo: style)
    }
    /// Feldname wie im Vorsorgeheft: klein, fett, gesperrt, Großbuchstaben.
    static let caption = Font.custom("AtkinsonHyperlegible-Bold", size: 12.5, relativeTo: .caption)

    static let corner: CGFloat = 3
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
        Text(text.uppercased())
            .font(Pass.caption)
            .tracking(0.9)
            .foregroundStyle(Pass.mute)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Stempel: Rahmen in Stempelrot, leicht schräg.
struct PassStamp: View {
    let text: String
    var angle: Double = -4
    init(_ text: String, angle: Double = -4) { self.text = text; self.angle = angle }
    var body: some View {
        Text(text.uppercased())
            .font(Pass.head(12, relativeTo: .caption))
            .tracking(0.8)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(Pass.stamp)
            .padding(.horizontal, 7).padding(.vertical, 4)
            .overlay(RoundedRectangle(cornerRadius: 2).stroke(Pass.stamp, lineWidth: 2))
            .rotationEffect(.degrees(angle))
    }
}

/// Tintenlinie (1,5 pt) oder Haarlinie.
struct PassRule: View {
    var strong = true
    var body: some View {
        Rectangle().fill(strong ? Pass.ink : Pass.rule).frame(height: strong ? 1.5 : 1)
    }
}

/// Formularfeld mit Kante links in Pass-Blau.
struct PassField<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 6) { content }
            .padding(.horizontal, 12).padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Pass.paper)
            .overlay(alignment: .leading) { Rectangle().fill(Pass.blue).frame(width: 4) }
            .overlay(RoundedRectangle(cornerRadius: Pass.corner).stroke(Pass.rule, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: Pass.corner))
    }
}

/// Markenzeichen 1: Wochen-Streifen wie das Gravidogramm im Mutterpass (40 Säulen, Drittel-Grenzen).
struct GravidogramStrip: View {
    let week: Int
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Canvas { ctx, size in
                let w = size.width / 40
                for i in 0..<40 {
                    let current = i == week, done = i < week
                    let height = size.height * (current ? 1 : (done ? 0.7 : 0.35))
                    let rect = CGRect(x: CGFloat(i) * w + 1, y: size.height - height, width: max(w - 2.2, 1), height: height)
                    ctx.fill(Path(rect), with: .color(current ? Pass.stamp : (done ? Pass.ink : Pass.rule)))
                }
                for k in [13, 27] {
                    ctx.fill(Path(CGRect(x: CGFloat(k) * w - 1.2, y: 0, width: 1.5, height: size.height)), with: .color(Pass.mute))
                }
            }
            .frame(height: 40)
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
                ctx.fill(Path(CGRect(x: x, y: 6, width: 1, height: h)), with: .color(Pass.ink))
                if c % 10 == 0 {
                    ctx.draw(Text("\(c)").font(.system(size: 8, weight: .semibold)).foregroundColor(Pass.ink),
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

/// Nummerierte Zeile mit Wert rechts (statt Kacheln mit Symbol im Farbkreis).
struct PassRow: View {
    let number: String
    let title: String
    var value: String = ""
    var body: some View {
        HStack(spacing: 12) {
            Text(number).font(Pass.head(13, relativeTo: .footnote)).foregroundStyle(Pass.stamp).frame(minWidth: 26, alignment: .leading)
            Text(title).font(Pass.body(16, bold: true)).foregroundStyle(Pass.ink)
            Spacer(minLength: 8)
            Text(value).font(Pass.body(13, relativeTo: .footnote)).foregroundStyle(Pass.mute).monospacedDigit()
            Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Pass.rule)
        }
        .padding(.vertical, 12)
        .contentShape(Rectangle())
    }
}
