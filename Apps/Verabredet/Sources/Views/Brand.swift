import SwiftUI
import PhotoCore

/// Schriften des Grundstils „Programmheft“: DM Serif Display (Titel), DM Sans (Text), Fragment Mono (Uhrzeiten, Zähler).
/// Alle drei SIL Open Font License (`Resources/Fonts`). Alle Größen wachsen mit der Textgröße des iPhones mit.
enum Typo {
    static func head(_ size: CGFloat, _ style: Font.TextStyle = .title) -> Font {
        .custom("DMSerifDisplay-Regular", size: size, relativeTo: style)
    }

    static func text(_ size: CGFloat, _ weight: Font.Weight = .regular, _ style: Font.TextStyle = .body) -> Font {
        .custom("DM Sans", size: size, relativeTo: style).weight(weight)
    }

    static func mono(_ size: CGFloat, _ style: Font.TextStyle = .title) -> Font {
        .custom("FragmentMono-Regular", size: size, relativeTo: style)
    }

    /// Kleine Zeile über einem Abschnitt („SAMSTAG, 19. DEZEMBER“), in Großbuchstaben, dunkelgrau.
    static let kicker = text(12, .bold, .caption)
    static let body = text(16, .regular, .body)
    static let small = text(13, .regular, .footnote)
}

/// Kleine Zeile in Großbuchstaben über einem Abschnitt.
struct Kicker: View {
    let text: String
    var body: some View {
        Text(text.uppercased())
            .font(Typo.kicker)
            .tracking(0.6)
            .foregroundStyle(Palette.sub)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Doppelte Kopflinie (2 px + Haarlinie) wie unter einem Zeitungstitel. Markenzeichen des Stils.
struct DoubleRule: View {
    var body: some View {
        VStack(spacing: 2) {
            Rectangle().fill(Palette.ink).frame(height: Palette.rule)
            Rectangle().fill(Palette.ink).frame(height: Palette.hairline)
        }
        .accessibilityHidden(true)
    }
}

/// Haarlinie zwischen Zeilen.
struct Hair: View {
    var color: Color = Palette.hair
    var body: some View {
        Rectangle().fill(color).frame(height: Palette.hairline).accessibilityHidden(true)
    }
}

/// Stellvertreter für ein Personenbild (Beispiel-Personen haben keine Fotos): Kopf und Schultern als Fläche, eckig.
struct Silhouette: View {
    var size: CGFloat = 24
    var body: some View {
        ZStack {
            Rectangle().fill(Palette.hair)
            GeometryReader { geo in
                let w = geo.size.width
                Circle().fill(Palette.sub).frame(width: w * 0.38, height: w * 0.38).position(x: w / 2, y: w * 0.36)
                Ellipse().fill(Palette.sub).frame(width: w * 0.78, height: w * 0.6).position(x: w / 2, y: w * 0.98)
            }
            .clipped()
        }
        .frame(width: size, height: size)
        .clipped()
        .accessibilityHidden(true)
    }
}

/// Zeichen „echt“ (Echtheits-Prüfung bestanden): grünes Schild mit Wort, nie nur Farbe.
struct VerifiedMark: View {
    var date: Date?
    var demo = false
    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "checkmark.shield").font(.system(size: 12, weight: .semibold))
            Text(date.map { T("verified.short.date", $0.dayMonth) } ?? T("verified.short"))
                .font(Typo.text(13, .bold, .footnote))
            if demo {
                Text(T("common.sample")).font(Typo.text(11, .semibold, .caption2)).foregroundStyle(Palette.sub)
            }
        }
        .foregroundStyle(Palette.accent)
        .accessibilityElement(children: .combine)
    }
}

/// Eine Person klein unter dem Plan: Bild-Stellvertreter, Vorname, Alter, „echt“. Der Plan bleibt das Hauptobjekt.
struct PersonLine: View {
    let person: Person
    var detail: String?

    var body: some View {
        HStack(spacing: 8) {
            Silhouette(size: 22)
            Text("\(person.firstName), \(person.age)").font(Typo.text(14, .medium, .subheadline)).foregroundStyle(Palette.ink)
            if let detail {
                Text(detail).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub).lineLimit(1)
            }
            if person.verifiedAt != nil { VerifiedMark() }
        }
    }
}

/// Stempelrahmen (gerade, nicht schräg: passt auch bei großer Schrift und langen Sprachen).
struct Stamp: View {
    let top: String
    let big: String
    let bottom: String
    var color: Color = Palette.ink
    var bigFont: Font = Typo.mono(30, .title)

    var body: some View {
        VStack(spacing: 0) {
            Text(top).font(Typo.text(12, .semibold, .caption))
            Text(big).font(bigFont).monospacedDigit().multilineTextAlignment(.center)
            Text(bottom).font(Typo.text(12, .bold, .caption)).multilineTextAlignment(.center)
        }
        .foregroundStyle(color)
        .padding(.horizontal, 10).padding(.vertical, 6)
        .overlay(Rectangle().stroke(color, lineWidth: Palette.rule))
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

/// Leuchtmarker hinter einem Wort (nur für das, was diese Woche zählt).
struct Marked: View {
    let text: String
    var font: Font = Typo.head(30)
    var body: some View {
        Text(text).font(font).foregroundStyle(Palette.onMarker)
            .padding(.horizontal, 3)
            .background(Palette.marker)
    }
}

/// Großer eckiger Knopf (Flaschengrün), optional mit Zusatz rechts („noch 4 diese Woche“).
struct BlockButtonStyle: ButtonStyle {
    var filled = true
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.text(17, .bold, .headline))
            .foregroundStyle(filled ? Palette.onAccent : Palette.ink)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(filled ? Palette.accent : Palette.card)
            .overlay(Rectangle().stroke(filled ? Palette.accent : Palette.ink, lineWidth: filled ? 0 : 1.5))
            .opacity(configuration.isPressed ? 0.8 : 1)
            .contentShape(Rectangle())
    }
}

extension ButtonStyle where Self == BlockButtonStyle {
    static var block: BlockButtonStyle { BlockButtonStyle() }
    static var blockOutline: BlockButtonStyle { BlockButtonStyle(filled: false) }
}

/// Auswahlfeld in einer Reihe (Tag, Uhrzeit, Absicht): schwarz gefüllt, wenn gewählt.
struct SegmentCell: View {
    let title: String
    var sub: String?
    let selected: Bool
    var mono = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Text(title).font(mono ? Typo.mono(16, .body) : Typo.text(15, selected ? .bold : .regular, .body))
                    .lineLimit(1).minimumScaleFactor(0.6)
                if let sub {
                    Text(sub).font(Typo.text(11, .regular, .caption2)).lineLimit(1)
                }
            }
            .foregroundStyle(selected ? Palette.paper : Palette.ink)
            .frame(maxWidth: .infinity, minHeight: 44)
            .padding(.vertical, 4)
            .background(selected ? Palette.ink : Palette.card)
            .overlay(Rectangle().stroke(Palette.ink, lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Wählbares Wort (Vorschläge, Stadtteile, Satzanfänge): eckiger Rahmen.
struct WordChip: View {
    let title: String
    var selected = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Typo.text(15, selected ? .bold : .medium, .body))
                .foregroundStyle(selected ? Palette.onAccent : Palette.ink)
                .padding(.horizontal, 12).padding(.vertical, 9)
                .background(selected ? Palette.accent : Palette.card)
                .overlay(Rectangle().stroke(selected ? Palette.accent : Palette.ink, lineWidth: 1))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Zeile einer Faktentabelle („Stadtteil · Wieden, 4. Bezirk“).
struct FactRow: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 0) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(label).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub).frame(width: 92, alignment: .leading)
                    Text(value).font(Typo.text(15, .regular, .body)).foregroundStyle(Palette.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(label).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
                    Text(value).font(Typo.text(15, .regular, .body)).foregroundStyle(Palette.ink)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 9)
            Hair()
        }
        .accessibilityElement(children: .combine)
    }
}

/// Bildschirm-Hintergrund des Stils (kühles Grau, ohne Verlauf).
extension View {
    func paperBackground() -> some View {
        background(Palette.paper.ignoresSafeArea())
    }
}

/// Lokale Bezahlseite (aus Blättern heraus): Kern-Bezahlseite mit allen Pflichtangaben.
struct PaywallCover: ViewModifier {
    @Environment(CoreServices.self) private var core
    @Binding var isPresented: Bool

    func body(content: Content) -> some View {
        content.fullScreenCover(isPresented: $isPresented) {
            PaywallView(content: core.paywall) { isPresented = false }
                .environment(core)
                .environment(\.theme, AppRecipe.theme)
        }
    }
}

extension View {
    func paywallCover(_ isPresented: Binding<Bool>) -> some View {
        modifier(PaywallCover(isPresented: isPresented))
    }
}
