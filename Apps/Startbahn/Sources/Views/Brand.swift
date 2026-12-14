import SwiftUI
import PhotoCore

/// Schriften des Grundstils „Höhenluft“: nur Geist (SIL Open Font License, `Resources/Fonts`) in Light, Regular und SemiBold –
/// moderne Grotesk, große Zahlen leicht. Alle Größen wachsen mit der Textgröße des iPhones mit.
enum Typo {
    static func head(_ size: CGFloat, _ style: Font.TextStyle = .largeTitle) -> Font {
        .custom("Geist-SemiBold", size: size, relativeTo: style)
    }

    static func text(_ size: CGFloat, _ weight: Font.Weight = .regular, _ style: Font.TextStyle = .body) -> Font {
        switch weight {
        case .bold, .heavy, .black, .semibold, .medium: return .custom("Geist-SemiBold", size: size, relativeTo: style)
        case .light, .thin, .ultraLight: return .custom("Geist-Light", size: size, relativeTo: style)
        default: return .custom("Geist-Regular", size: size, relativeTo: style)
        }
    }

    /// Zeiten, Nummern, Kürzel: gleich breite Ziffern.
    static func mono(_ size: CGFloat, _ style: Font.TextStyle = .body) -> Font {
        .custom("Geist-SemiBold", size: size, relativeTo: style).monospacedDigit()
    }

    /// Große, leichte Zahlen (Zeiten, Beträge, Zähler).
    static func light(_ size: CGFloat, _ style: Font.TextStyle = .largeTitle) -> Font {
        .custom("Geist-Light", size: size, relativeTo: style).monospacedDigit()
    }

    /// Kleine Bezeichnung über einem Wert.
    static let label = text(12, .regular, .caption)
}

/// Bezeichnung über einem Wert: „GATE“, „SITZ“.
struct FieldLabel: View {
    let text: String
    var body: some View {
        Text(text)
            .font(Typo.label)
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

/// Markenzeichen 1 (Runde 2): große, leichte Zeit wie eine Anzeigetafel ohne Kästen – feine Fuge unter jeder Ziffer.
/// Klein (unter 20 pt) als ruhige Marke mit getönter Fläche, z. B. „OK“ in der Abflugliste.
struct FlapText: View {
    let text: String
    var size: CGFloat = 22
    var warn = false

    var body: some View {
        Group {
            if size < 20 {
                Text(text)
                    .font(Typo.text(12, .semibold, .caption))
                    .foregroundStyle(warn ? Palette.signal : Palette.accent)
                    .padding(.horizontal, 9).padding(.vertical, 5)
                    .background(warn ? Palette.signalTint : Palette.tint, in: Capsule())
            } else {
                HStack(spacing: 1) {
                    ForEach(Array(text.enumerated()), id: \.offset) { _, ch in
                        Text(String(ch))
                            .font(Typo.light(size * 1.6))
                            .foregroundStyle(warn ? Palette.signal : Palette.ink)
                            .overlay(alignment: .bottom) {
                                if ch.isNumber {
                                    Rectangle().fill(warn ? Palette.signal : Palette.hair).frame(height: 1.5)
                                }
                            }
                    }
                }
            }
        }
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
    }
}

/// Markenzeichen 2: helle Bordkarte mit feiner Perforation und Abriss rechts, Schatten statt Rahmen. Links der Inhalt, rechts der Abschnitt.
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
                .overlay(Rectangle().stroke(Palette.hair, style: StrokeStyle(lineWidth: 1.5, dash: [5, 4])))
            stub.padding(.vertical, 12).padding(.horizontal, 6)
                .frame(width: stubWidth)
        }
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous)
            .stroke(emphasized ? Palette.accent : Palette.hair, lineWidth: emphasized ? 2 : Palette.rule))
        .shadow(color: Palette.shadow, radius: 10, y: 4)
        .overlay(alignment: .topTrailing) { notch.offset(x: -(stubWidth - 7), y: -9) }
        .overlay(alignment: .bottomTrailing) { notch.offset(x: -(stubWidth - 7), y: 9) }
    }

    private var notch: some View {
        Circle().fill(Palette.paper).frame(width: 14, height: 14)
            .overlay(Circle().stroke(Palette.hair, lineWidth: Palette.rule))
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
                    Text(from).font(Typo.light(36))
                    Spacer(minLength: 4)
                    Text(aircraft.isEmpty ? FlightNumber.display(number) : FlightNumber.display(number) + " · " + aircraft)
                        .font(Typo.label).foregroundStyle(Palette.muted).lineLimit(1).minimumScaleFactor(0.6)
                    Spacer(minLength: 4)
                    Text(to).font(Typo.light(36))
                }
                HStack {
                    Text(dep.clock(in: Airports.find(from)?.timeZone)).font(Typo.text(15).monospacedDigit())
                    Spacer()
                    Text(Int(arr.timeIntervalSince(dep) / 60).hoursMinutes).font(Typo.text(12)).foregroundStyle(Palette.muted)
                    Spacer()
                    Text(arr.clock(in: Airports.find(to)?.timeZone)).font(Typo.text(15).monospacedDigit())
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
            .font(Typo.text(11, .semibold, .caption)).foregroundStyle(Color.white)
            .lineLimit(1).minimumScaleFactor(0.6)
        }
        .frame(height: 26)
        .background(Palette.surface)
        .clipShape(Capsule())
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
            .font(Typo.text(9.5, .semibold, .caption2))
            .foregroundStyle(Palette.muted)
            .padding(.horizontal, 7).padding(.vertical, 3)
            .background(Palette.surface, in: Capsule())
            .accessibilityLabel(T("sample.a11y"))
    }
}

/// Kleine umrandete Marke (Stand, „erfragen“).
struct OutlineTag: View {
    let text: String
    var color: Color = Palette.ink
    var body: some View {
        Text(text)
            .font(Typo.text(11, .semibold, .caption2))
            .foregroundStyle(color)
            .padding(.horizontal, 9).padding(.vertical, 4)
            .background(color.opacity(0.1), in: Capsule())
            .lineLimit(1)
    }
}

/// Kennzeichen „EU 261“ beim Betrag (Runde 2: ruhige getönte Marke statt Stempel).
struct Stamp: View {
    let text: String
    var body: some View {
        Text(text)
            .font(Typo.text(12, .semibold, .caption))
            .foregroundStyle(Palette.accent)
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(Palette.tint, in: Capsule())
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
                Rectangle().fill(Palette.hair).frame(height: 1)
            }
    }
}

/// Großer Seitentitel (Hepta Slab), linksbündig, ohne Begrüßung.
struct PageTitle: View {
    let text: String
    var size: CGFloat = 32
    var body: some View {
        Text(text).font(Typo.head(size * 0.94)).tracking(-0.4).foregroundStyle(Palette.ink)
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
            .font(Typo.text(16, .semibold, .headline))
            .frame(maxWidth: .infinity, minHeight: 54)
            .foregroundStyle(outlined ? Palette.ink : Palette.onAccent)
            .background(outlined ? Palette.card : Palette.accent, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Palette.hair, lineWidth: outlined ? 1 : 0))
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}
