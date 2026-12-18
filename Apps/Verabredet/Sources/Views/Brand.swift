import SwiftUI
import PhotoCore

/// Schrift des Grundstils „Doppelpunkt“: Inter (variabel, SIL Open Font License, `Resources/Fonts`) – Titel halbfett, Text normal,
/// Uhrzeiten und Zähler groß und leicht mit gleich breiten Ziffern. Alle Größen wachsen mit der Textgröße des iPhones mit.
enum Typo {
    static func head(_ size: CGFloat, _ style: Font.TextStyle = .title) -> Font {
        .custom("Inter", size: size, relativeTo: style).weight(.semibold)
    }

    static func text(_ size: CGFloat, _ weight: Font.Weight = .regular, _ style: Font.TextStyle = .body) -> Font {
        .custom("Inter", size: size, relativeTo: style).weight(weight)
    }

    /// Große, leichte Zahlen (Uhrzeiten, Zähler).
    static func mono(_ size: CGFloat, _ style: Font.TextStyle = .title) -> Font {
        .custom("Inter", size: size, relativeTo: style).weight(.light).monospacedDigit()
    }

    /// Kleine Zeile über einem Abschnitt („SAMSTAG, 19. DEZEMBER“), in Großbuchstaben, grau.
    static let kicker = text(12, .semibold, .caption)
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

/// Trenner unter einem Titel: eine feine Haarlinie (Stil „Doppelpunkt“; früher doppelte Kopflinie).
struct DoubleRule: View {
    var body: some View {
        Rectangle().fill(Palette.hair).frame(height: Palette.hairline)
            .accessibilityHidden(true)
    }
}

/// Markenzeichen: zwei Punkte (Duo) – Jade und Minze.
struct DuoDots: View {
    var size: CGFloat = 7
    var body: some View {
        HStack(spacing: size * 0.4) {
            Circle().fill(Palette.accent).frame(width: size, height: size)
            Circle().fill(Palette.marker).frame(width: size, height: size)
        }
        .accessibilityHidden(true)
    }
}

/// Markenzeile oben auf einem Bildschirm: zwei Punkte und App-Name, rechts eine optionale Aktion (wie im Wochenblatt).
struct BrandBar<Trailing: View>: View {
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(spacing: 6) {
            DuoDots(size: 8)
            Text(T("app.name")).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            trailing
        }
        .padding(.top, 8)
    }
}

/// Haarlinie zwischen Zeilen.
struct Hair: View {
    var color: Color = Palette.hair
    var body: some View {
        Rectangle().fill(color).frame(height: Palette.hairline).accessibilityHidden(true)
    }
}

/// Stellvertreter für ein Personenbild (Beispiel-Personen haben keine Fotos): Kopf und Schultern als Fläche, rund.
struct Silhouette: View {
    var size: CGFloat = 24
    var body: some View {
        ZStack {
            Circle().fill(Palette.hair)
            GeometryReader { geo in
                let w = geo.size.width
                Circle().fill(Palette.sub).frame(width: w * 0.38, height: w * 0.38).position(x: w / 2, y: w * 0.36)
                Ellipse().fill(Palette.sub).frame(width: w * 0.78, height: w * 0.6).position(x: w / 2, y: w * 0.98)
            }
            .clipped()
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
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
            DuoDots(size: 6)
            Text("\(person.firstName), \(person.age)").font(Typo.text(14, .medium, .subheadline)).foregroundStyle(Palette.ink)
                .lineLimit(1).fixedSize()
            if let detail {
                Text(detail).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub).lineLimit(1)
            }
            if person.verifiedAt != nil { VerifiedMark() }
        }
    }
}

/// Hervorgehobene Kachel (früher Stempelrahmen): zarte Fläche, große leichte Zahl.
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
        .padding(.horizontal, 12).padding(.vertical, 8)
        .background(Palette.tint, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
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
            .padding(.horizontal, 6)
            .background(Palette.marker, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

/// Großer, weich gerundeter Knopf (Jade), optional mit Zusatz rechts („noch 4 diese Woche“).
struct BlockButtonStyle: ButtonStyle {
    var filled = true
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.text(17, .semibold, .headline))
            .foregroundStyle(filled ? Palette.onAccent : Palette.ink)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(filled ? Palette.accent : Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(filled ? Color.clear : Palette.hair, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.8 : 1)
            .contentShape(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
    }
}

extension ButtonStyle where Self == BlockButtonStyle {
    static var block: BlockButtonStyle { BlockButtonStyle() }
    static var blockOutline: BlockButtonStyle { BlockButtonStyle(filled: false) }
}

/// Auswahlfeld in einer Reihe (Tag, Uhrzeit, Absicht): dunkel gefüllt, wenn gewählt, sonst hellgraue Fläche.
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
            .foregroundStyle(selected ? Palette.card : Palette.ink)
            .frame(maxWidth: .infinity, minHeight: 44)
            .padding(.vertical, 4)
            .background(selected ? Palette.ink : Palette.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(selected ? Color.clear : Palette.hair, lineWidth: 1))
            .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Wählbares Wort (Vorschläge, Stadtteile, Satzanfänge): runde Kapsel.
struct WordChip: View {
    let title: String
    var selected = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Typo.text(15, selected ? .semibold : .medium, .body))
                .foregroundStyle(selected ? Palette.onAccent : Palette.ink)
                .padding(.horizontal, 14).padding(.vertical, 9)
                .background(selected ? Palette.accent : Palette.card, in: Capsule())
                .overlay(Capsule().stroke(selected ? Color.clear : Palette.hair, lineWidth: 1))
                .contentShape(Capsule())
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

/// Bildschirm-Hintergrund des Stils (sehr helles, kühles Grau, ohne Verlauf).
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
