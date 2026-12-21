import SwiftUI
import PhotoCore

/// Schriften des Grundstils „Taktlinie“: Onest für Text, Outfit für Zahlen und Überschriften (SIL Open Font License, `Resources/Fonts`) –
/// moderne Grotesk, große Zahlen leicht. Alle Größen wachsen mit der Textgröße des iPhones mit.
enum Typo {
    static func head(_ size: CGFloat, _ style: Font.TextStyle = .largeTitle) -> Font {
        .custom("Outfit-Medium", size: size, relativeTo: style)
    }

    static func text(_ size: CGFloat, _ weight: Font.Weight = .regular, _ style: Font.TextStyle = .body) -> Font {
        switch weight {
        case .bold, .heavy, .black, .semibold, .medium: return .custom("Onest-SemiBold", size: size, relativeTo: style)
        case .light, .thin, .ultraLight: return .custom("Outfit-Light", size: size, relativeTo: style)
        default: return .custom("Onest-Regular", size: size, relativeTo: style)
        }
    }

    /// Zeiten, Nummern, Kürzel: gleich breite Ziffern.
    static func mono(_ size: CGFloat, _ style: Font.TextStyle = .body) -> Font {
        .custom("Onest-SemiBold", size: size, relativeTo: style).monospacedDigit()
    }

    /// Große, leichte Zahlen (Zeiten, Beträge, Zähler).
    static func light(_ size: CGFloat, _ style: Font.TextStyle = .largeTitle) -> Font {
        .custom("Outfit-Light", size: size, relativeTo: style).monospacedDigit()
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
                if warn {
                    // Nur Ausnahmen bekommen eine Marke (Blindprüfung 15.12.: Pillen für „Planmäßig“ wirkten wie Standard).
                    Text(text)
                        .font(Typo.text(12, .semibold, .caption))
                        .foregroundStyle(Palette.signal)
                        .padding(.horizontal, 9).padding(.vertical, 5)
                        .background(Palette.signalTint, in: Capsule())
                } else {
                    HStack(spacing: 5) {
                        Circle().fill(Palette.good).frame(width: 6, height: 6)
                        Text(text).font(Typo.text(13, .regular, .caption)).foregroundStyle(Palette.muted)
                    }
                }
            } else {
                HStack(spacing: 1) {
                    ForEach(Array(text.enumerated()), id: \.offset) { _, ch in
                        if ch == ":" {
                            // Markenzeichen „Taktlinie“: Doppelpunkt aus zwei kurzen Strichen in der Akzentfarbe.
                            VStack(spacing: size * 0.28) {
                                Capsule().fill(Palette.accent).frame(width: size * 0.42, height: 3)
                                Capsule().fill(Palette.accent).frame(width: size * 0.42, height: 3)
                            }
                            .padding(.horizontal, size * 0.12)
                        } else {
                        Text(String(ch))
                            .font(Typo.light(size * 1.6))
                            .foregroundStyle(warn ? Palette.signal : Palette.ink)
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
struct BoardingPassCard<Main: View, Stub: View>: View {
    var baseStubWidth: CGFloat = 96
    var emphasized = false
    @ViewBuilder var main: Main
    @ViewBuilder var stub: Stub
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Bei sehr großer Schrift wird der Abriss breiter, damit „Terminal“/„Sitz“ lesbar bleiben (Bildschirmfoto 18.12.).
    private var stubWidth: CGFloat { typeSize.isAccessibilitySize ? baseStubWidth * 1.35 : baseStubWidth }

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
            .stroke(emphasized ? Palette.accent : Palette.hair, lineWidth: emphasized ? 1.5 : Palette.rule))
        // Kein Schatten, nur feine Linie (Blindprüfung 15.12.). Kerben genau über der Perforation, halb in die Karte geschnitten (nur die innere Hälfte hat eine Linie).
        .overlay(alignment: .topTrailing) { notch(top: true).offset(x: -(stubWidth - 6), y: -7) }
        .overlay(alignment: .bottomTrailing) { notch(top: false).offset(x: -(stubWidth - 6), y: 7) }
    }

    private func notch(top: Bool) -> some View {
        Circle().fill(Palette.paper).frame(width: 14, height: 14)
            .overlay(Circle().trim(from: top ? 0 : 0.5, to: top ? 0.5 : 1)
                .stroke(Palette.hair, lineWidth: Palette.rule))
            .accessibilityHidden(true)
    }
}

/// Bordkarte eines Flugs (Start): Kürzel groß, Dauer und Ankunft in Ortszeit, rechts Sitz/Terminal oder Tag.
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
        BoardingPassCard {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline) {
                    Text(from).font(Typo.light(36)).lineLimit(1).minimumScaleFactor(0.5).layoutPriority(1)
                    Spacer(minLength: 4)
                    Text(aircraft.isEmpty ? FlightNumber.display(number) : FlightNumber.display(number) + " · " + aircraft)
                        .font(Typo.label).foregroundStyle(Palette.muted).lineLimit(1).minimumScaleFactor(0.6)
                    Spacer(minLength: 4)
                    Text(to).font(Typo.light(36)).lineLimit(1).minimumScaleFactor(0.5).layoutPriority(1)
                }
                HStack {
                    // Die Abflugzeit steht schon groß darüber (Design-Abnahme D1), hier nur Dauer und Ankunft.
                    Text(Int(arr.timeIntervalSince(dep) / 60).hoursMinutes).font(Typo.text(12)).foregroundStyle(Palette.muted).lineLimit(1).minimumScaleFactor(0.5)
                    Spacer()
                    Text(arr.clock(in: Airports.find(to)?.timeZone)).font(Typo.text(15).monospacedDigit()).lineLimit(1).minimumScaleFactor(0.6).layoutPriority(1)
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

/// Umstieg als Hauptfigur (Design-Abnahme D1): maßstäbliche Linie, 6 pt hoch, der Puffer als grüner Abschnitt mit „45 min Luft“ darüber.
/// Was angenommen ist (Weg, Gateschluss), steht erst nach Antippen da.
struct ConnectionStrip: View {
    let connection: Plan.Connection
    var arrival: Date
    var departure: Date
    var timeZone: TimeZone?
    @State private var showAssumptions = false

    var body: some View {
        let atGate = arrival.addingTimeInterval(TimeInterval(connection.walkMinutes * 60))
        let gateClose = departure.addingTimeInterval(TimeInterval(-Plan.gateCloseMinutes * 60))
        let good = connection.buffer != .missed
        let tone: Color = connection.buffer == .good ? Palette.good : Palette.signal
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { geo in
                let total = max(1, departure.timeIntervalSince(arrival))
                let from = geo.size.width * CGFloat(min(1, max(0, atGate.timeIntervalSince(arrival) / total)))
                let to = geo.size.width * CGFloat(min(1, max(0, gateClose.timeIntervalSince(arrival) / total)))
                ZStack(alignment: .topLeading) {
                    Text(good ? T("conn.air", connection.spareMinutes.hoursMinutes) : T("conn.missed"))
                        .font(Typo.text(17, .semibold, .headline)).foregroundStyle(tone).lineLimit(1).minimumScaleFactor(0.7)
                        .frame(width: geo.size.width)
                        // Mittig über dem Abschnitt, aber nie über den Rand hinaus.
                        .offset(x: good ? min(max((from + to) / 2 - geo.size.width / 2, -geo.size.width / 4), geo.size.width / 4) : 0)
                    Capsule().fill(Palette.hair).frame(height: 6).offset(y: 28)
                    if good { Capsule().fill(tone).frame(width: max(6, to - from), height: 6).offset(x: from, y: 28) }
                }
            }
            .frame(height: 36)
            HStack(alignment: .top) {
                moment(arrival, T("conn.arrive"), .leading)
                Spacer()
                moment(departure, T("detail.departure"), .trailing)
            }
            if showAssumptions {
                Text(T("conn.assume", connection.walkMinutes, Plan.gateCloseMinutes))
                    .font(Typo.text(13)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { withAnimation(.snappy) { showAssumptions.toggle() } }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(T("conn.assume", connection.walkMinutes, Plan.gateCloseMinutes))
    }

    private func moment(_ d: Date, _ label: String, _ align: HorizontalAlignment) -> some View {
        VStack(alignment: align, spacing: 2) {
            Text(d.clock(in: timeZone)).font(Typo.text(15, .semibold).monospacedDigit()).foregroundStyle(Palette.ink)
            Text(label).font(Typo.text(11.5, .regular, .caption)).foregroundStyle(Palette.muted)
        }
    }

}

/// Markenzeichen „Flug auf der Startbahn“ (Design-Abnahme D2): Mittelstriche einer Bahn über die volle Breite, darauf das Flugzeug
/// von oben. Auf dem Start rückt es mit der Restzeit vor, im Flug und im Logbuch zeigt dieselbe Bahn die Strecke.
struct RunwayLine: View {
    /// 0 = Bahnanfang, 1 = Bahnende.
    let progress: Double

    private static let dash = dynamicDash
    private static var dynamicDash: Color { Palette.dynamic(0xAEBBC8, 0x4A586A) }

    /// Fortschritt bis zum Abflug: Das Flugzeug rollt in den letzten 24 Stunden los.
    static func untilDeparture(_ departure: Date, now: Date) -> Double {
        min(1, max(0, 1 - departure.timeIntervalSince(now) / 86_400))
    }

    /// Fortschritt auf der Strecke nach den eingetragenen Zeiten.
    static func enRoute(departure: Date, arrival: Date, now: Date) -> Double {
        guard arrival > departure else { return now < departure ? 0 : 1 }
        return min(1, max(0, now.timeIntervalSince(departure) / arrival.timeIntervalSince(departure)))
    }

    var body: some View {
        GeometryReader { geo in
            let plane: CGFloat = 28
            let x = CGFloat(min(1, max(0, progress))) * max(0, geo.size.width - plane)
            ZStack(alignment: .leading) {
                Canvas { ctx, size in
                    var left: CGFloat = 0
                    while left + 14 <= size.width {
                        // Unter dem Flugzeug bleibt die Bahn frei.
                        if left + 14 < x - 4 || left > x + plane + 4 {
                            ctx.fill(Path(CGRect(x: left, y: size.height / 2 - 1.5, width: 14, height: 3)), with: .color(Self.dash))
                        }
                        left += 24
                    }
                }
                Image(systemName: "airplane").resizable().scaledToFit()
                    .foregroundStyle(Palette.ink)
                    .frame(width: plane, height: plane)
                    .offset(x: x)
            }
        }
        .frame(height: 30)
        .accessibilityHidden(true)
    }
}

/// Kennzeichnung „BEISPIEL“ (Freigabetest: Beispieldaten dürfen nie wie echte aussehen).
struct SampleTag: View {
    var body: some View {
        Text(T("sample.tag"))
            .font(Typo.text(11, .regular, .caption2))
            .foregroundStyle(Palette.muted)
            .accessibilityLabel(T("sample.a11y"))
    }
}

/// Woher die Zeiten eines Flugs kommen: „Beispiel“ oder „von Hand“. Ohne Flugdaten-Quelle steht hier nie „planmäßig“.
struct SourceTag: View {
    let source: FlightSource
    var body: some View {
        switch source {
        case .sample: SampleTag()
        case .user:
            Text(T("source.hand")).font(Typo.text(13, .regular, .caption)).foregroundStyle(Palette.muted)
                .accessibilityLabel(T("detail.source.user"))
        case .provider: EmptyView()
        }
    }
}

/// Kleine umrandete Marke (Stand, „erfragen“).
/// Stand überall gleich: Punkt + Wort (Blindprüfung 2, 15.12.: keine gemischten Pillen).
struct OutlineTag: View {
    let text: String
    var color: Color = Palette.muted
    var body: some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 6, height: 6)
            Text(text).font(Typo.text(12, .semibold, .caption2)).foregroundStyle(color).lineLimit(1)
        }
    }
}

/// Kennzeichen „EU 261“ beim Betrag (Runde 2: ruhige getönte Marke statt Stempel).
struct Stamp: View {
    let text: String
    /// Geldbeträge in der Warnfarbe (Bernstein), sonst Akzent.
    var money = false
    var body: some View {
        Text(text)
            .font(Typo.text(12, .semibold, .caption))
            .foregroundStyle(money ? Palette.signal : Palette.accent)
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(money ? Palette.signalTint : Palette.tint, in: Capsule())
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
            // Blindprüfung 3: schlanker Hauptknopf; Zweitaktionen als Textverweis ohne Rahmen.
            .font(Typo.text(16, outlined ? .regular : .semibold, .headline))
            .frame(maxWidth: .infinity, minHeight: outlined ? 44 : 56)
            .foregroundStyle(outlined ? Palette.accent : Palette.onAccent)
            .background(outlined ? Color.clear : Palette.accent, in: Capsule())
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}
