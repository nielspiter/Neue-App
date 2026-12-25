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

/// Markenzeichen: zwei Kreise (Duo) – einer voll, daneben ein freier Platz. Dieselbe Sprache wie `StateDots`.
struct DuoDots: View {
    var size: CGFloat = 7
    var body: some View {
        HStack(spacing: size * 0.4) {
            Circle().fill(Palette.accent).frame(width: size, height: size)
            Circle().strokeBorder(Palette.accent, lineWidth: max(1.2, size * 0.18)).frame(width: size, height: size)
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
                .lineLimit(1).minimumScaleFactor(0.5)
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

/// Kreis einer Person: ihre Farbe und der Anfangsbuchstabe statt eines erfundenen Fotos. Dieselbe Farbe trägt ihre Figur im
/// Ortsbild und ihr Punkt im Stand.
struct InitialCircle: View {
    let name: String
    let color: Color
    var size: CGFloat = 24

    init(person: Person, size: CGFloat = 24) {
        self.init(name: person.firstName, color: PersonTint.color(person.id), size: size)
    }

    init(name: String, color: Color = Palette.you, size: CGFloat = 24) {
        self.name = name
        self.color = color
        self.size = size
    }

    var body: some View {
        Text(name.prefix(1).uppercased())
            .font(.custom("Inter", fixedSize: size * 0.4).weight(.semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(color, in: Circle())
            .accessibilityHidden(true)
    }
}

/// Marke „Beispiel“: steht an jeder erfundenen Person, überall wo ihr Name steht.
struct SampleMark: View {
    var body: some View {
        Text(T("common.sample"))
            .font(Typo.text(12, .semibold, .caption))
            .foregroundStyle(Palette.sub)
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, 7).padding(.vertical, 2)
            .overlay(Capsule().stroke(Palette.sub.opacity(0.45), lineWidth: 1))
            .accessibilityLabel(T("sample.person.a11y"))
    }
}

/// Zeichen „echt“ (Echtheits-Prüfung bestanden): grünes Schild mit Wort; ist kein Platz, nur das Schild.
struct VerifiedMark: View {
    var date: Date?

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 3) {
                symbol
                Text(label).font(Typo.text(13, .semibold, .footnote)).lineLimit(1).fixedSize()
            }
            symbol
        }
        .foregroundStyle(Palette.accent)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
    }

    private var label: String { date.map { T("verified.short.date", $0.dayMonth) } ?? T("verified.short") }
    private var symbol: some View { Image(systemName: "checkmark.shield").font(.system(size: 12, weight: .semibold)) }
}

/// Was hinter dem Namen steht: „Beispiel“ bei erfundenen Personen, sonst „echt“, wenn geprüft.
struct PersonMark: View {
    let person: Person

    var body: some View {
        if person.isSample { SampleMark() } else if let date = person.verifiedAt { VerifiedMark(date: date) }
    }
}

/// Eine Person klein unter dem Plan: Anfangsbuchstabe, Vorname, Alter, Marke. Der Name bleibt immer in einer Zeile.
struct PersonLine: View {
    let person: Person
    var size: CGFloat = 22

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                InitialCircle(person: person, size: size)
                name
                PersonMark(person: person)
            }
            VStack(alignment: .leading, spacing: 4) {
                name
                PersonMark(person: person)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var name: some View {
        Text(person.nameAge).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.ink)
            .lineLimit(1).fixedSize()
    }
}

/// Leiser grauer Hinweis (13 Punkt), z. B. „Alle Personen hier sind Beispiele“.
struct NoteLine: View {
    let text: String

    var body: some View {
        Text(text).font(Typo.small).foregroundStyle(Palette.sub)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Runder Drei-Punkte-Knopf für selten Gebrauchtes (Melden, Absagen).
struct MoreMenu<Items: View>: View {
    @ViewBuilder var items: Items

    var body: some View {
        Menu { items } label: {
            Image(systemName: "ellipsis").font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.ink)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(T("mine.more"))
    }
}

/// Abschnittstitel mit feiner Linie.
struct SectionLine: View {
    let text: String

    var body: some View {
        HStack(spacing: 10) {
            Text(text).font(Typo.text(14, .semibold, .subheadline)).foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
                .layoutPriority(1)
            Hair()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Großer, weich gerundeter Knopf (Jade), optional mit Zusatz rechts („noch 4 diese Woche“).
struct BlockButtonStyle: ButtonStyle {
    var filled = true
    @Environment(\.isEnabled) private var enabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.text(17, .semibold, .headline))
            // Gesperrt: ruhige Fläche mit lesbarer Schrift statt eines durchscheinenden Knopfs.
            .foregroundStyle(!enabled ? Palette.sub : filled ? Palette.onAccent : Palette.ink)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(!enabled ? Palette.tint : filled ? Palette.accent : Palette.card,
                        in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous)
                .stroke(filled && enabled ? Color.clear : Palette.hair, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.8 : 1)
            .contentShape(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
    }
}

extension ButtonStyle where Self == BlockButtonStyle {
    static var block: BlockButtonStyle { BlockButtonStyle() }
    static var blockOutline: BlockButtonStyle { BlockButtonStyle(filled: false) }
}

/// Auswahlfeld in einer Reihe (Uhrzeit, Absicht): grün gefüllt, wenn gewählt, sonst nur eine Linie.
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
            .foregroundStyle(selected ? Palette.onAccent : Palette.ink)
            .padding(.horizontal, 6)
            .frame(maxWidth: .infinity, minHeight: 44)
            .padding(.vertical, 4)
            .background(selected ? Palette.accent : Palette.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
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

/// Bildschirm-Hintergrund des Stils (Weiß, dunkel ein grünliches Schwarz; ohne Verlauf).
extension View {
    func paperBackground() -> some View {
        background(Palette.paper.ignoresSafeArea())
    }
}

/// Für Seiten ohne Titelleiste: Beim Blättern läuft der Inhalt nicht unter Uhr und Batterie durch.
extension View {
    func clearStatusBar() -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(Palette.paper, ignoresSafeAreaEdges: .top)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}

/// Die Plus-Seite, von überall aus gleich geöffnet.
struct PaywallCover: ViewModifier {
    @Environment(CoreServices.self) private var core
    @Binding var isPresented: Bool

    func body(content: Content) -> some View {
        content.fullScreenCover(isPresented: $isPresented) {
            PlusView { isPresented = false }
                .environment(core)
                .environment(\.theme, AppRecipe.theme)
        }
    }
}

/// Offene Zeile in „Ich“ und in den Einstellungen: Titel, darunter leise eine Erklärung, rechts Wert und Zeichen.
struct SettingRow: View {
    let title: String
    var detail: String?
    var value: String?
    /// Pfeil nach rechts, Pfeil nach außen (Internetseite) oder nichts.
    var symbol: String? = "chevron.right"
    var color: Color = Palette.ink
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .center, spacing: 10) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(Typo.text(17, .regular, .body)).foregroundStyle(color)
                    if let detail { Text(detail).font(Typo.small).foregroundStyle(Palette.sub) }
                    if let value, typeSize.isAccessibilitySize { valueText(value) }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                if let value, !typeSize.isAccessibilitySize { valueText(value) }
                if let symbol {
                    Image(systemName: symbol).font(.system(size: 12, weight: .semibold)).foregroundStyle(Palette.sub)
                        .accessibilityHidden(true)
                }
            }
            .padding(.vertical, 8)
            .frame(minHeight: 54)
            .contentShape(Rectangle())
            Hair()
        }
    }

    private func valueText(_ value: String) -> some View {
        Text(value).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
    }
}

/// Listen und Formulare auf demselben Grund wie der Rest der App.
extension View {
    func paperList() -> some View {
        scrollContentBackground(.hidden).background(Palette.paper.ignoresSafeArea())
    }
}

extension View {
    func paywallCover(_ isPresented: Binding<Bool>) -> some View {
        modifier(PaywallCover(isPresented: isPresented))
    }
}
