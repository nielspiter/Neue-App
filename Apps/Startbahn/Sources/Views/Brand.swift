import SwiftUI
import PhotoCore

/// Schriften des Grundstils „Bordkarte“: Hepta Slab für Überschriften und Flughafen-Kürzel, Geist für Text,
/// Geist Mono für Zeiten, Nummern und Bezeichnungen (alle SIL Open Font License, `Resources/Fonts`).
/// Alle Größen wachsen mit der Textgröße des iPhones mit.
enum Typo {
    static func head(_ size: CGFloat, _ style: Font.TextStyle = .largeTitle) -> Font {
        .custom("HeptaSlab-ExtraBold", size: size, relativeTo: style)
    }

    static func text(_ size: CGFloat, _ weight: Font.Weight = .regular, _ style: Font.TextStyle = .body) -> Font {
        let name: String
        switch weight {
        case .bold, .heavy, .black: name = "Geist-ExtraBold"
        case .semibold, .medium: name = "Geist-SemiBold"
        default: name = "Geist-Regular"
        }
        return .custom(name, size: size, relativeTo: style)
    }

    static func mono(_ size: CGFloat, _ style: Font.TextStyle = .body) -> Font {
        .custom("GeistMono-Bold", size: size, relativeTo: style)
    }

    /// Kleine Bezeichnung in Großbuchstaben (wie auf einer Bordkarte).
    static let label = mono(10.5, .caption2)
}

/// Bezeichnung über einem Wert: „GATE“, „SITZ“.
struct FieldLabel: View {
    let text: String
    var body: some View {
        Text(text.uppercased(with: AppLang.locale))
            .font(Typo.label).tracking(0.8)
            .foregroundStyle(Palette.muted)
            .lineLimit(1).minimumScaleFactor(0.7)
    }
}

/// Abschnitts-Kopf: Bezeichnung links, Wert rechts, wie eine Zeile der Abflugtafel.
struct SectionRow: View {
    let title: String
    var trailing: String = ""

    var body: some View {
        HStack {
            FieldLabel(text: title)
            Spacer()
            if !trailing.isEmpty { FieldLabel(text: trailing) }
        }
        .padding(.top, 20).padding(.bottom, 8)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Markenzeichen 1: Klappziffern wie auf der Abflugtafel. Jedes Zeichen in eigenem Feld mit Mittelfuge.
struct FlapText: View {
    let text: String
    var size: CGFloat = 22
    var warn = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 2) {
            ForEach(Array(text.enumerated()), id: \.offset) { _, ch in
                Text(String(ch))
                    .font(Typo.mono(size, .title2))
                    .foregroundStyle(warn ? Color.white : Palette.paper)
                    .frame(minWidth: size * 0.86)
                    .padding(.vertical, size * 0.22).padding(.horizontal, 1)
                    .background(warn ? Palette.signal : Palette.ink, in: RoundedRectangle(cornerRadius: 2))
                    .overlay { Rectangle().fill(Palette.paper.opacity(0.45)).frame(height: 1) }
            }
        }
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
    }
}

/// Markenzeichen 2: Bordkarte mit Perforation und Abriss rechts. Links der Inhalt, rechts der Abschnitt.
struct BoardingPass<Main: View, Stub: View>: View {
    var stubWidth: CGFloat = 96
    var emphasized = false
    @ViewBuilder var main: Main
    @ViewBuilder var stub: Stub

    var body: some View {
        HStack(spacing: 0) {
            main.padding(.horizontal, 14).padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
            Rectangle().fill(Color.clear).frame(width: 2)
                .overlay(Rectangle().stroke(Palette.ink, style: StrokeStyle(lineWidth: 2, dash: [5, 4])))
            stub.padding(.vertical, 12).padding(.horizontal, 6)
                .frame(width: stubWidth)
        }
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius))
        .overlay(RoundedRectangle(cornerRadius: Palette.radius).stroke(Palette.ink, lineWidth: emphasized ? 2.5 : Palette.rule))
        .overlay(alignment: .topTrailing) { notch.offset(x: -(stubWidth - 7), y: -9) }
        .overlay(alignment: .bottomTrailing) { notch.offset(x: -(stubWidth - 7), y: 9) }
    }

    private var notch: some View {
        Circle().fill(Palette.paper).frame(width: 16, height: 16)
            .overlay(Circle().stroke(Palette.ink, lineWidth: Palette.rule))
            .accessibilityHidden(true)
    }
}

/// Bordkarte eines Flugs (Start, Hinzufügen): Kürzel groß, Zeiten in Ortszeit, rechts Sitz/Terminal oder Tag.
struct FlightPass: View {
    let number: String
    let from: String
    let to: String
    let dep: Date
    let arr: Date
    var aircraft = ""
    var stubTop: (String, String)
    var stubBottom: (String, String)? = nil

    var body: some View {
        BoardingPass {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline) {
                    Text(from).font(Typo.head(34, .largeTitle))
                    Spacer(minLength: 4)
                    Text(aircraft.isEmpty ? FlightNumber.display(number) : FlightNumber.display(number) + " · " + aircraft)
                        .font(Typo.label).foregroundStyle(Palette.muted).lineLimit(1).minimumScaleFactor(0.6)
                    Spacer(minLength: 4)
                    Text(to).font(Typo.head(34, .largeTitle))
                }
                HStack {
                    Text(dep.clock(in: Airports.find(from)?.timeZone)).font(Typo.mono(15))
                    Spacer()
                    Text(Int(arr.timeIntervalSince(dep) / 60).hoursMinutes).font(Typo.text(12)).foregroundStyle(Palette.muted)
                    Spacer()
                    Text(arr.clock(in: Airports.find(to)?.timeZone)).font(Typo.mono(15))
                }
            }
            .foregroundStyle(Palette.ink)
        } stub: {
            VStack(spacing: 4) {
                FieldLabel(text: stubTop.0)
                Text(stubTop.1).font(Typo.mono(17)).foregroundStyle(Palette.ink).lineLimit(1).minimumScaleFactor(0.6)
                if let b = stubBottom {
                    FieldLabel(text: b.0).padding(.top, 4)
                    Text(b.1).font(Typo.mono(17)).foregroundStyle(Palette.ink).lineLimit(1).minimumScaleFactor(0.6)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Umsteige-Zeitstreifen (SOLL.md V2): Weg zum Anschluss und freier Puffer als Streifen, Ampel in Worten.
struct ConnectionStrip: View {
    let connection: Plan.Connection

    var body: some View {
        let walk = max(1, connection.walkMinutes)
        let spare = connection.spareMinutes
        let tone: Color = connection.buffer == .good ? Palette.good : Palette.signal
        GeometryReader { geo in
            let total = CGFloat(max(connection.gapMinutes, walk))
            let walkW = geo.size.width * CGFloat(walk) / total
            HStack(spacing: 0) {
                Text(T("conn.walk")).frame(width: max(0, min(walkW, geo.size.width)))
                    .background(Palette.muted)
                if spare > 0 {
                    Text(T("conn.spare", spare.hoursMinutes)).frame(maxWidth: .infinity).background(tone)
                }
            }
            .font(Typo.mono(11, .caption)).foregroundStyle(Color.white)
            .lineLimit(1).minimumScaleFactor(0.6)
        }
        .frame(height: 30)
        .clipShape(RoundedRectangle(cornerRadius: Palette.radius))
        .overlay(RoundedRectangle(cornerRadius: Palette.radius).stroke(Palette.ink, lineWidth: Palette.rule))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T(bufferKey) + ", " + T("conn.spare", max(spare, 0).hoursMinutes))
    }

    var bufferKey: String {
        switch connection.buffer {
        case .good: return "conn.good"
        case .tight: return "conn.tight"
        case .missed: return "conn.missed"
        }
    }
}

/// Kennzeichnung „BEISPIEL“ (Freigabetest: Beispieldaten dürfen nie wie echte aussehen).
struct SampleTag: View {
    var body: some View {
        Text(T("sample.tag"))
            .font(Typo.mono(9, .caption2)).tracking(1)
            .foregroundStyle(Palette.muted)
            .padding(.horizontal, 4).padding(.vertical, 2)
            .overlay(RoundedRectangle(cornerRadius: 2).stroke(Palette.muted, lineWidth: 1))
            .accessibilityLabel(T("sample.a11y"))
    }
}

/// Kleine umrandete Marke (Stand, „erfragen“).
struct OutlineTag: View {
    let text: String
    var color: Color = Palette.ink
    var body: some View {
        Text(text.uppercased(with: AppLang.locale))
            .font(Typo.mono(10, .caption2)).tracking(0.6)
            .foregroundStyle(color)
            .padding(.horizontal, 6).padding(.vertical, 3)
            .overlay(RoundedRectangle(cornerRadius: Palette.radius).stroke(color, lineWidth: 1.5))
            .lineLimit(1)
    }
}

/// Stempel „EU 261“ beim Betrag (Rechte-Bildschirm).
struct Stamp: View {
    let text: String
    var body: some View {
        Text(text.uppercased(with: AppLang.locale))
            .font(Typo.head(13, .footnote))
            .foregroundStyle(Palette.signal)
            .padding(.horizontal, 8).padding(.vertical, 5)
            .overlay(RoundedRectangle(cornerRadius: Palette.radius).stroke(Palette.signal, lineWidth: 2.5))
            .rotationEffect(.degrees(-5))
    }
}

/// Tabellenzeile mit Haarlinie oben (statt Karte).
struct TableRow<Content: View>: View {
    var strong = false
    @ViewBuilder var content: Content
    var body: some View {
        HStack(spacing: 10) { content }
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .top) {
                Rectangle().fill(strong ? Palette.ink : Palette.hair).frame(height: strong ? Palette.rule : 1)
            }
    }
}

/// Großer Seitentitel (Hepta Slab), linksbündig, ohne Begrüßung.
struct PageTitle: View {
    let text: String
    var size: CGFloat = 32
    var body: some View {
        Text(text).font(Typo.head(size)).foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 6).padding(.bottom, 10)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Knopf im Stil: Block, vollflächig (Haupt) oder umrandet.
struct BlockButtonStyle: ButtonStyle {
    var outlined = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.head(15, .headline))
            .frame(maxWidth: .infinity, minHeight: 52)
            .foregroundStyle(outlined ? Palette.ink : Palette.onAccent)
            .background(outlined ? Color.clear : Palette.accent, in: RoundedRectangle(cornerRadius: Palette.radius))
            .overlay(RoundedRectangle(cornerRadius: Palette.radius).stroke(Palette.ink, lineWidth: outlined ? Palette.rule : 0))
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}
