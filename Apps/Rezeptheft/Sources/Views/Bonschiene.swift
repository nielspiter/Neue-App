import SwiftUI
import UIKit
import PhotoCore

// Grundstil „Bonschiene“ (Entwurf v2, Platz 1): Schriften, Formen und wiederkehrende Bausteine an einer Stelle.
// Farben: `Palette` in Recipe.swift. Werte: entwuerfe/v2/theme-werte.md.

/// Schrift-Rangordnung. Alle Stufen wachsen mit der eingestellten Schriftgröße (Dynamic Type) über `relativeTo`.
enum Typo {
    /// PostScript-Namen der Dateien in Resources/Fonts (UIAppFonts in project.yml).
    static let mono = "JetBrainsMono-ExtraBold"
    static let text = "GolosText-Regular"
    static let textBold = "GolosText-Bold"
    static let textHeavy = "GolosText-ExtraBold"

    /// Bildschirmtitel („Diese Woche“, „Einkauf“). Normale Schreibweise, damit lange Wörter umbrechen.
    static func screenTitle(_ size: CGFloat = 28) -> Font { .custom(textHeavy, size: size, relativeTo: .title) }
    /// Gerichtname in einem Bon.
    static func dishTitle(_ size: CGFloat = 26) -> Font { .custom(textHeavy, size: size, relativeTo: .title2) }
    /// Abschnittsüberschrift („Zubereitung · 5 Schritte“, „Einkauf · 14 offen“).
    static func section(_ size: CGFloat = 19) -> Font { .custom(textHeavy, size: size, relativeTo: .title3) }
    /// Kochmodus-Schritt.
    static func step(_ size: CGFloat = 31) -> Font { .custom(textHeavy, size: size, relativeTo: .largeTitle) }
    /// Zeilentitel (Rezept, Zutat).
    static func rowTitle(_ size: CGFloat = 18) -> Font { .custom(textBold, size: size, relativeTo: .headline) }
    /// Lesetext.
    static func body(_ size: CGFloat = 17) -> Font { .custom(text, size: size, relativeTo: .body) }
    /// Lesetext fett.
    static func bodyBold(_ size: CGFloat = 17) -> Font { .custom(textBold, size: size, relativeTo: .body) }
    /// Mengen in der Bon-Spalte und andere Zahlen (Monospace, gleich breite Ziffern).
    static func amount(_ size: CGFloat = 17) -> Font { .custom(mono, size: size, relativeTo: .body) }
    /// Große Zahlen (Portionen, Anzahl im Register).
    static func number(_ size: CGFloat = 30) -> Font { .custom(mono, size: size, relativeTo: .title) }
    /// Etikett und Stempel (nur kurze Wörter, Großbuchstaben).
    static func label(_ size: CGFloat = 14) -> Font { .custom(mono, size: size, relativeTo: .subheadline) }
    /// Zweittext (nie kleiner als 15 pt, Farbe `Palette.mute`).
    static func note(_ size: CGFloat = 15) -> Font { .custom(text, size: size, relativeTo: .subheadline) }
    /// Knopf.
    static func button(_ size: CGFloat = 18, heavy: Bool = false) -> Font {
        .custom(heavy ? textHeavy : textBold, size: size, relativeTo: .headline)
    }
    /// Beschriftung der Menüleiste (aktiver Reiter ExtraBold).
    static func tab(_ size: CGFloat = 13, heavy: Bool = false) -> Font {
        .custom(heavy ? textHeavy : textBold, size: size, relativeTo: .caption)
    }

    /// Laufweite der Etiketten (+0,04 em bei 14 pt).
    static let labelTracking: CGFloat = 0.6
}

/// Formwerte: keine Rundung, harte Linien.
enum Bon {
    static let radius: CGFloat = 0
    /// Rahmen von Knöpfen, Symbol-Quadraten, Haken.
    static let border: CGFloat = 2
    /// Stempel-Etikett und gestrichelte Kästen.
    static let stamp: CGFloat = 1.5
    /// Gestrichelte Trennlinie in Bons.
    static let rule: CGFloat = 1
    static let dash: [CGFloat] = [4, 3]
    /// Höhe der Zackenkante unter einem abgerissenen Bon.
    static let tear: CGFloat = 8
    static let tooth: CGFloat = 14
    /// Schiene über den Tages-Bons.
    static let rail: CGFloat = 6
    /// Symbol-Quadrat und Hauptknopf.
    static let square: CGFloat = 48
    static let buttonHeight: CGFloat = 56
}

/// Zackenkante: nach unten zeigende Dreiecke (abgerissener Bon).
struct ZigzagEdge: Shape {
    var tooth: CGFloat = Bon.tooth

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard rect.width > 0, rect.height > 0 else { return path }
        let count = max(1, Int((rect.width / max(1, tooth)).rounded()))
        let width = rect.width / CGFloat(count)
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        for index in 0..<count {
            let x = rect.minX + CGFloat(index) * width
            path.addLine(to: CGPoint(x: x + width / 2, y: rect.maxY))
            path.addLine(to: CGPoint(x: x + width, y: rect.minY))
        }
        path.closeSubpath()
        return path
    }
}

/// Waagrechte Linie (für gestrichelte Trenner).
struct HLine: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

/// Punktraster der Speisefelder.
struct DotGrid: Shape {
    var spacing: CGFloat = 6
    var dot: CGFloat = 1.3

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard spacing > 0 else { return path }
        var y = rect.minY + spacing / 2
        while y < rect.maxY {
            var x = rect.minX + spacing / 2
            while x < rect.maxX {
                path.addRect(CGRect(x: x - dot / 2, y: y - dot / 2, width: dot, height: dot))
                x += spacing
            }
            y += spacing
        }
        return path
    }
}

/// Gestrichelte Trennlinie in Bons.
struct DashedRule: View {
    var color: Color = Palette.sep

    var body: some View {
        HLine()
            .stroke(color, style: StrokeStyle(lineWidth: Bon.rule, dash: Bon.dash))
            .frame(height: Bon.rule)
            .accessibilityHidden(true)
    }
}

/// Bon: weiße Fläche ohne Rahmen und ohne Rundung, auf Wunsch mit Zackenkante unten.
struct BonModifier: ViewModifier {
    var padding: CGFloat = 16
    var torn: Bool = false
    var fill: Color = Palette.card

    func body(content: Content) -> some View {
        VStack(spacing: 0) {
            content
                .padding(padding)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(fill)
            if torn {
                ZigzagEdge()
                    .fill(fill)
                    .frame(height: Bon.tear)
                    .accessibilityHidden(true)
            }
        }
    }
}

extension View {
    /// Bon (Karte) im Grundstil.
    func bon(padding: CGFloat = 16, torn: Bool = false, fill: Color = Palette.card) -> some View {
        modifier(BonModifier(padding: padding, torn: torn, fill: fill))
    }

    /// Eingabefeld: weiß mit 2-pt-Rahmen.
    func bonField(padding: CGFloat = 12) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.card)
            .overlay(Rectangle().strokeBorder(Palette.ink, lineWidth: Bon.border))
    }

    /// Gestrichelter Kasten (freie Tage, „Danach“, Hinweise).
    func dashedBox(color: Color = Palette.ink) -> some View {
        overlay(
            Rectangle()
                .strokeBorder(color, style: StrokeStyle(lineWidth: Bon.stamp, dash: Bon.dash))
        )
    }

    /// Edelstahlgrund für ganze Bildschirme.
    func steelBackground() -> some View {
        background(Palette.bg.ignoresSafeArea())
    }
}

/// Titel der Navigationsleiste in der Titelschrift (einmal beim Start).
@MainActor
enum BonAppearance {
    private static var applied = false

    static func apply() {
        guard !applied else { return }
        applied = true
        let ink = UIColor(Palette.ink)
        var largeAttrs: [NSAttributedString.Key: Any] = [.foregroundColor: ink]
        var inlineAttrs: [NSAttributedString.Key: Any] = [.foregroundColor: ink]
        if let large = UIFont(name: Typo.textHeavy, size: 30) {
            largeAttrs[.font] = UIFontMetrics(forTextStyle: .largeTitle).scaledFont(for: large)
        }
        if let inline = UIFont(name: Typo.textHeavy, size: 17) {
            inlineAttrs[.font] = UIFontMetrics(forTextStyle: .headline).scaledFont(for: inline)
        }
        UINavigationBar.appearance().largeTitleTextAttributes = largeAttrs
        UINavigationBar.appearance().titleTextAttributes = inlineAttrs
    }
}

/// Kurzes Etikett in Großbuchstaben mit Sperrung („ZULETZT GESPEICHERT“, „IN DIESEM SCHRITT“).
struct Kicker: View {
    let text: String
    var color: Color = Palette.ink

    init(_ text: String, color: Color = Palette.ink) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text.uppercased(with: AppLanguage.locale))
            .font(Typo.label())
            .tracking(Typo.labelTracking)
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Stempel-Etikett: Rahmen 1,5 pt, Großbuchstaben („HEUTE · ABEND“, „INSTAGRAM“, „PLUS“).
struct Stamp: View {
    let text: String
    var color: Color = Palette.accent
    var filled: Bool = false

    init(_ text: String, color: Color = Palette.accent, filled: Bool = false) {
        self.text = text
        self.color = color
        self.filled = filled
    }

    var body: some View {
        Text(text.uppercased(with: AppLanguage.locale))
            .font(Typo.label(13))
            .tracking(Typo.labelTracking)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(filled ? Palette.card : color)
            .padding(.horizontal, 7)
            .padding(.vertical, 4)
            .background(filled ? color : Color.clear)
            .overlay(Rectangle().strokeBorder(color, lineWidth: Bon.stamp))
    }
}

/// Abschnittsüberschrift mit optionalem Zusatz rechts.
struct SectionTitle<Trailing: View>: View {
    let text: String
    let trailing: Trailing

    init(_ text: String, @ViewBuilder trailing: () -> Trailing) {
        self.text = text
        self.trailing = trailing()
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(text)
                .font(Typo.section())
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            trailing
        }
    }
}

extension SectionTitle where Trailing == EmptyView {
    init(_ text: String) {
        self.init(text) { EmptyView() }
    }
}

/// Schild „PLUS“.
struct PlusBadge: View {
    var body: some View {
        Stamp(T("common.plus"), color: Palette.ink)
    }
}

/// Rezeptbild; ohne Bild ein Speisefeld (Farbe mit Punktraster), Ecken 0.
struct RecipeImage: View {
    let data: Data?
    let title: String

    var body: some View {
        ZStack {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Rectangle().fill(Palette.food[Self.index(for: title, count: Palette.food.count)])
                DotGrid().fill(Color.black.opacity(0.2))
            }
        }
        .clipShape(Rectangle())
        .accessibilityHidden(true)
    }

    static func initial(_ title: String) -> String {
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return t.first.map { String($0).uppercased() } ?? "·"
    }

    /// Feste Farbe je Titel (gleicher Titel → gleiche Farbe).
    static func index(for title: String, count: Int) -> Int {
        guard count > 0 else { return 0 }
        let sum = title.unicodeScalars.reduce(0) { ($0 &+ Int($1.value)) % 10_007 }
        return sum % count
    }
}

/// Hauptknopf: Bonrot, eckig, keine Verläufe.
struct FilledButtonStyle: ButtonStyle {
    var height: CGFloat
    var fontSize: CGFloat
    @Environment(\.isEnabled) private var isEnabled

    init(height: CGFloat = Bon.buttonHeight, fontSize: CGFloat = 18) {
        self.height = height
        self.fontSize = fontSize
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.button(fontSize))
            .foregroundStyle(Palette.onAccent)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: height)
            .padding(.horizontal, 12)
            .background(Palette.accent)
            .opacity(isEnabled ? (configuration.isPressed ? 0.85 : 1) : 0.45)
            .contentShape(Rectangle())
    }
}

/// Knopf zweiter Ordnung: 2-pt-Rahmen in Tinte.
struct OutlineButtonStyle: ButtonStyle {
    var tint: Color
    var height: CGFloat
    var fontSize: CGFloat
    @Environment(\.isEnabled) private var isEnabled

    init(tint: Color = Palette.ink, height: CGFloat = Bon.buttonHeight, fontSize: CGFloat = 18) {
        self.tint = tint
        self.height = height
        self.fontSize = fontSize
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.button(fontSize))
            .foregroundStyle(tint)
            .multilineTextAlignment(.center)
            .frame(minHeight: height)
            .padding(.horizontal, 16)
            .background(Palette.card)
            .overlay(Rectangle().strokeBorder(Palette.ink, lineWidth: Bon.border))
            .opacity(isEnabled ? (configuration.isPressed ? 0.7 : 1) : 0.45)
            .contentShape(Rectangle())
    }
}

/// Symbol-Quadrat mit Rahmen (Profil, Schließen, Woche vor/zurück).
struct SquareIconButton: View {
    let symbol: String
    let label: String
    var size: CGFloat = Bon.square
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            SquareIcon(symbol: symbol, size: size)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Inhalt eines Symbol-Quadrats (auch für NavigationLink und ShareLink).
struct SquareIcon: View {
    let symbol: String
    var size: CGFloat = Bon.square

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 20, weight: .semibold))
            .foregroundStyle(Palette.ink)
            .frame(width: size, height: size)
            .overlay(Rectangle().strokeBorder(Palette.ink, lineWidth: Bon.border))
            .contentShape(Rectangle())
    }
}

/// Zwei-Wege-Umschalter (g/ml | US): Rahmen 2 pt, aktiv gefüllt in Tinte.
struct BonSegments<Value: Hashable>: View {
    let options: [(Value, String)]
    @Binding var selection: Value

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options.indices, id: \.self) { index in
                let option = options[index]
                let on = option.0 == selection
                Button {
                    if !on { Haptics.tick() }
                    selection = option.0
                } label: {
                    Text(option.1)
                        .font(Typo.button(16))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(on ? Palette.card : Palette.ink)
                        .padding(.horizontal, 12)
                        .frame(minWidth: 56, minHeight: 48)
                        .background(on ? Palette.ink : Color.clear)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .background(Palette.card)
        .overlay(Rectangle().strokeBorder(Palette.ink, lineWidth: Bon.border))
    }
}

/// Zeile einer Rezeptliste: Speisefeld, Titel, Herkunft, Minuten.
struct RecipeRow: View {
    let recipe: SavedRecipe

    var body: some View {
        HStack(spacing: 12) {
            RecipeImage(data: recipe.imageData, title: recipe.title)
                .frame(width: 48, height: 48)
            VStack(alignment: .leading, spacing: 3) {
                Text(recipe.title)
                    .font(Typo.rowTitle())
                    .foregroundStyle(Palette.ink)
                    .lineLimit(2)
                HStack(spacing: 6) {
                    Text(recipe.originLabel)
                    if let m = recipe.minutes {
                        Text("·")
                        Text(T("common.minutes", m))
                    }
                }
                .font(Typo.note())
                .foregroundStyle(Palette.mute)
                .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

extension SavedRecipe {
    /// Kurzer Quellen-Stempel („INSTAGRAM“, „KOCHBUCH“).
    var originStamp: String {
        switch origin {
        case "social", "web":
            let raw = (sourceName ?? "").replacingOccurrences(of: "www.", with: "")
            let first = raw.split(separator: ".").first.map(String.init) ?? ""
            return first.isEmpty ? T("stamp.web") : first
        case "photo": return T("stamp.photo")
        case "screenshot": return T("stamp.screenshot")
        case "text": return T("stamp.text")
        default: return T("stamp.manual")
        }
    }
}
