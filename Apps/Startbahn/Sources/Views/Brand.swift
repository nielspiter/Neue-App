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
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Abschnitts-Kopf: Bezeichnung links, Wert rechts, wie eine Zeile der Abflugtafel.
struct SectionRow: View {
    let title: String
    var trailing: String = ""

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            FieldLabel(text: title)
            Spacer(minLength: 8)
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
                            // Doppelpunkt aus zwei runden Punkten in der Akzentfarbe (Striche lasen sich als Gleichheitszeichen).
                            VStack(spacing: size * 0.36) {
                                Circle().fill(Palette.accent).frame(width: size * 0.15, height: size * 0.15)
                                Circle().fill(Palette.accent).frame(width: size * 0.15, height: size * 0.15)
                            }
                            .padding(.horizontal, size * 0.13)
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

    private var stubWidth: CGFloat { baseStubWidth }

    /// Bei Bedienungshilfe-Größen steht der Abschnitt unter der Karte, die Perforation läuft dann waagrecht.
    var body: some View {
        if typeSize.isAccessibilitySize { hoch } else { quer }
    }

    private var hoch: some View {
        VStack(alignment: .leading, spacing: 0) {
            main.padding(14).frame(maxWidth: .infinity, alignment: .leading)
            Rectangle().fill(Color.clear).frame(height: 2)
                .overlay(Rectangle().stroke(Palette.hair, style: StrokeStyle(lineWidth: 1.5, dash: [5, 4])))
            stub.padding(14).frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: Palette.rule))
    }

    private var quer: some View {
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
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Kürzel mit seiner Uhrzeit als eine Zeile (sehr große Schrift); passt sie nicht, steht die Zeit darunter.
    private func ortZeit(_ code: String, _ d: Date) -> some View {
        let zeit = d.clock(in: Airports.find(code)?.timeZone)
        return ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 16) { Text(code); Text(zeit) }
            VStack(alignment: .leading, spacing: 0) { Text(code); Text(zeit) }
        }
        .font(Typo.light(28, .title))
    }

    private func abschnitt(_ paar: (String, String)) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(paar.0).font(Typo.label).foregroundStyle(Palette.muted)
            Text(paar.1).font(Typo.mono(17)).foregroundStyle(Palette.ink)
        }
    }

    var body: some View {
        if typeSize.isAccessibilitySize {
            BoardingPassCard {
                VStack(alignment: .leading, spacing: 12) {
                    ortZeit(from, dep)
                    ortZeit(to, arr)
                }
                .foregroundStyle(Palette.ink)
            } stub: {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top, spacing: 28) { abschnitt(stubTop); if let stubBottom { abschnitt(stubBottom) } }
                    VStack(alignment: .leading, spacing: 10) { abschnitt(stubTop); if let stubBottom { abschnitt(stubBottom) } }
                }
            }
            .accessibilityElement(children: .combine)
        } else {
            normal
        }
    }

    private var normal: some View {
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
                HStack(alignment: .firstTextBaseline) {
                    // Die Abflugzeit steht schon groß darüber (Design-Abnahme D1), hier nur Dauer und Ankunft.
                    Text(Int(arr.timeIntervalSince(dep) / 60).hoursMinutes).font(Typo.text(12)).foregroundStyle(Palette.muted).lineLimit(1).minimumScaleFactor(0.5)
                    Spacer()
                    VStack(alignment: .trailing, spacing: 0) {
                        Text(arr.clock(in: Airports.find(to)?.timeZone)).font(Typo.text(15).monospacedDigit())
                        Text(T("detail.arrival")).font(Typo.label).foregroundStyle(Palette.muted)
                    }
                    .lineLimit(1).minimumScaleFactor(0.6).layoutPriority(1)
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

/// Umstieg: maßstäbliche Linie von der Ankunft bis zum Abflug. Grau ist, was Weg und Gateschluss brauchen, grün die Reserve bis zum Abflug.
struct ConnectionStrip: View {
    let title: String
    let connection: Plan.Connection
    var arrival: Date
    var departure: Date
    var timeZone: TimeZone?

    /// Anteil der Reserve an der ganzen Umsteigezeit.
    static func share(_ c: Plan.Connection) -> Double {
        c.gapMinutes > 0 ? min(1, max(0, Double(c.spareMinutes) / Double(c.gapMinutes))) : 0
    }

    var body: some View {
        let good = connection.buffer != .missed
        let need = connection.gapMinutes - connection.spareMinutes
        VStack(alignment: .leading, spacing: 8) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 12) { kopf.lineLimit(1); Spacer(minLength: 8); dauer.lineLimit(1) }
                VStack(alignment: .leading, spacing: 2) { kopf; dauer }
            }
            Group {
                if good {
                    // Zahl in Grün, der Bezug dahinter in Tinte.
                    Text(T("conn.reserve", connection.spareMinutes.hoursMinutes)).foregroundColor(Palette.good).font(Typo.text(15, .semibold))
                        + Text(" " + T("conn.after", need)).foregroundColor(Palette.ink).font(Typo.text(15))
                } else {
                    Text(T("conn.missed")).font(Typo.text(15, .semibold)).foregroundColor(Palette.ink)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            GeometryReader { geo in
                ZStack(alignment: .trailing) {
                    Capsule().fill(Palette.runwayAhead)
                    if good { Capsule().fill(Palette.good).frame(width: max(8, geo.size.width * CGFloat(Self.share(connection)))) }
                }
            }
            .frame(height: 8)
            HStack(alignment: .top) {
                moment(arrival, T("conn.arrive"), .leading)
                Spacer()
                moment(departure, T("detail.departure"), .trailing)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("conn.assume", connection.walkMinutes, Plan.gateCloseMinutes))
    }

    private var kopf: some View { Text(title).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink) }
    private var dauer: some View {
        Text(connection.gapMinutes.hoursMinutes).font(Typo.text(17, .semibold, .headline).monospacedDigit()).foregroundStyle(Palette.ink)
    }

    private func moment(_ d: Date, _ label: String, _ align: HorizontalAlignment) -> some View {
        VStack(alignment: align, spacing: 2) {
            Text(d.clock(in: timeZone)).font(Typo.text(15, .semibold).monospacedDigit()).foregroundStyle(Palette.ink)
            Text(label).font(Typo.text(13, .regular, .caption)).foregroundStyle(Palette.muted)
        }
    }
}

/// Markenzeichen „Die Startbahn“: zwölf Mittelstriche für die letzten 24 Stunden vor dem Abflug (je zwei Stunden), darauf das
/// Flugzeug an der echten Stelle, am Ende die grüne Schwelle. Im Logbuch zeigt dieselbe Bahn den Weg um die Erde.
struct RunwayLine: View {
    /// 0 = Bahnanfang, 1 = Schwelle.
    let progress: Double
    var height: CGFloat = 28
    var plane: CGFloat = 24
    /// 0 = am Boden, 1 = über die Schwelle abgehoben.
    var lift: CGFloat = 0

    static let strokes = 12

    /// Ab drei Stunden vorher zeigt die Bahn nur noch die letzten vier: So haben „Los“, „Boarding“ und „Start“ Platz.
    static let closeUpHours = 4.0

    static func closeUp(_ moment: Date, departure: Date) -> Double {
        min(1, max(0, 1 - departure.timeIntervalSince(moment) / (closeUpHours * 3600)))
    }

    static func showsCloseUp(_ departure: Date, now: Date) -> Bool {
        let rest = departure.timeIntervalSince(now)
        return rest > 0 && rest <= 3 * 3600
    }

    /// Fortschritt bis zum Abflug: Das Flugzeug rollt in den letzten 24 Stunden los.
    static func untilDeparture(_ departure: Date, now: Date) -> Double {
        min(1, max(0, 1 - departure.timeIntervalSince(now) / 86_400))
    }

    /// Fortschritt auf der Strecke nach den eingetragenen Zeiten.
    static func enRoute(departure: Date, arrival: Date, now: Date) -> Double {
        guard arrival > departure else { return now < departure ? 0 : 1 }
        return min(1, max(0, now.timeIntervalSince(departure) / arrival.timeIntervalSince(departure)))
    }

    /// Wie viele Mittelstriche schon hinter dem Flugzeug liegen.
    /// Winziger Zuschlag: Genau auf dem Strich zählt der Strich als überrollt, auch wenn die Rechnung 1,9999999 ergibt.
    static func passed(_ progress: Double) -> Int { Int((min(1, max(0, progress)) * Double(strokes) + 1e-6).rounded(.down)) }

    var body: some View {
        GeometryReader { geo in
            let schwelle: CGFloat = 16
            let bahn = max(1, geo.size.width - schwelle)
            let p = CGFloat(min(1, max(0, progress)))
            let x = p * max(0, bahn - plane)
            ZStack(alignment: .leading) {
                Canvas { ctx, size in
                    let feld = bahn / CGFloat(Self.strokes), strich = feld * 0.62
                    for i in 0..<Self.strokes {
                        let left = CGFloat(i) * feld + (feld - strich) / 2
                        // Unter dem Flugzeug bleibt die Bahn frei.
                        guard left + strich < x - 2 || left > x + plane + 2 else { continue }
                        ctx.fill(Path(roundedRect: CGRect(x: left, y: size.height / 2 - 1.5, width: strich, height: 3), cornerRadius: 1.5),
                                 with: .color(left < x ? Palette.runwayPast : Palette.runwayAhead))
                    }
                    for i in 0..<2 {
                        ctx.fill(Path(roundedRect: CGRect(x: size.width - 9 + CGFloat(i) * 6, y: (size.height - 20) / 2, width: 3, height: 20), cornerRadius: 1.5),
                                 with: .color(Palette.accent))
                    }
                }
                Image(systemName: "airplane").resizable().scaledToFit()
                    .foregroundStyle(Palette.ink)
                    .frame(width: plane, height: plane)
                    .rotationEffect(.degrees(-12 * Double(lift)))
                    .offset(x: x + lift * (geo.size.width - x), y: -lift * height * 0.8)
                    .opacity(1 - Double(max(0, lift - 0.7) / 0.3))
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

/// Die Startbahn auf dem Start: 40 pt hoch, am Reisetag mit beschrifteten Marken. Beim Abflug hebt das Flugzeug einmal ab,
/// danach wird die Bahn zur Strecke von Kürzel zu Kürzel.
struct DepartureRunway: View {
    struct Mark: Equatable, Identifiable {
        let label: String
        let clock: String
        /// Stelle auf der Bahn, 0…1.
        let at: Double
        var id: String { label }
    }

    let flight: Flight
    let now: Date
    @State private var lift: CGFloat = 0
    /// Schon in der Luft: Strecke statt Bahn.
    @State private var route: Bool?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize

    private var flying: Bool { flight.departure <= now }

    /// Nur eingetragene Zeiten, dazu immer der Start. Marken außerhalb der letzten vier Stunden bleiben weg.
    static func marks(_ f: Flight) -> [Mark] {
        let tz = f.originAirport?.timeZone
        let own = [("runway.leave", f.leaveAt), ("runway.boarding", f.boardingAt)].compactMap { key, date -> Mark? in
            guard let date, date < f.departure, f.departure.timeIntervalSince(date) < RunwayLine.closeUpHours * 3600 else { return nil }
            return Mark(label: T(key), clock: date.clock(in: tz), at: RunwayLine.closeUp(date, departure: f.departure))
        }
        return own + [Mark(label: T("runway.start"), clock: f.departure.clock(in: tz), at: 1)]
    }

    /// Mitte jeder Beschriftung: nie über den Rand und nie über die nächste.
    static func centers(_ marks: [Mark], width: CGFloat, label: CGFloat) -> [CGFloat] {
        var out: [CGFloat] = [], limit = width - label / 2
        for m in marks.reversed() {
            let x = min(limit, max(label / 2, CGFloat(m.at) * (width - 16)))
            out.append(x)
            limit = x - label - 4
        }
        return out.reversed()
    }

    var body: some View {
        let inAir = route ?? flying
        let closeUp = !inAir && RunwayLine.showsCloseUp(flight.departure, now: now)
        VStack(spacing: 2) {
            RunwayLine(progress: inAir ? RunwayLine.enRoute(departure: flight.departure, arrival: flight.arrival, now: now)
                                       : closeUp || flying ? RunwayLine.closeUp(now, departure: flight.departure)
                                                           : RunwayLine.untilDeparture(flight.departure, now: now),
                       height: 40, plane: 28, lift: inAir ? 0 : lift)
                .overlay { if closeUp { ticks } }
            if inAir {
                HStack { Text(flight.origin); Spacer(); Text(flight.destination) }
                    .font(Typo.text(13, .semibold, .caption)).foregroundStyle(Palette.muted)
            } else if closeUp, !typeSize.isAccessibilitySize {
                labels
            } else if closeUp {
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(Self.marks(flight).dropLast()) { Text($0.label + " " + $0.clock) }
                }
                .font(Typo.text(15).monospacedDigit()).foregroundStyle(Palette.ink).frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: inAir)
        .onChange(of: flying) { _, up in if up { takeOff() } else { route = nil; lift = 0 } }
    }

    private var ticks: some View {
        GeometryReader { geo in
            ForEach(Self.marks(flight).dropLast()) { m in
                RoundedRectangle(cornerRadius: 1).fill(Palette.accent).frame(width: 2, height: 12)
                    .position(x: CGFloat(m.at) * (geo.size.width - 16), y: geo.size.height - 4)
            }
        }
    }

    private var labels: some View {
        let marks = Self.marks(flight)
        return GeometryReader { geo in
            let x = Self.centers(marks, width: geo.size.width, label: 62)
            ForEach(Array(marks.enumerated()), id: \.element.id) { i, m in
                VStack(spacing: 0) {
                    Text(m.label).foregroundStyle(Palette.muted)
                    Text(m.clock).foregroundStyle(Palette.ink).monospacedDigit()
                }
                .font(Typo.label).lineLimit(1).minimumScaleFactor(0.7)
                .frame(width: 62, alignment: .center)
                .position(x: x[i], y: 17)
            }
        }
        .frame(height: 34)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .combine)
    }

    /// 0,8 s über die Schwelle, danach die Strecke. „Bewegung reduzieren“: nur überblenden.
    private func takeOff() {
        guard !reduceMotion else { route = true; return }
        route = false
        withAnimation(.easeIn(duration: 0.8)) { lift = 1 }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(850))
            route = true
            lift = 0
        }
    }
}

/// Hohe Bordkarte beim Eintragen: Scannen oben, von Hand unter der Lochlinie, mit Kerben links und rechts.
struct AddPass<Top: View, Bottom: View>: View {
    @ViewBuilder let top: () -> Top
    @ViewBuilder let bottom: () -> Bottom

    var body: some View {
        VStack(spacing: 0) {
            top()
            GeometryReader { geo in
                Path { p in
                    p.move(to: CGPoint(x: 12, y: 0))
                    p.addLine(to: CGPoint(x: geo.size.width - 12, y: 0))
                }
                .stroke(Palette.runwayAhead, style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                notch(right: false).position(x: 0, y: 0)
                notch(right: true).position(x: geo.size.width, y: 0)
            }
            .frame(height: 1)
            .zIndex(1)
            bottom()
        }
        .frame(maxWidth: .infinity)
        // Rand im Hintergrund, damit die Kerben ihn überdecken.
        .background {
            RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).fill(Palette.card)
            RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).strokeBorder(Palette.hair, lineWidth: Palette.rule)
        }
    }

    /// Halb in die Karte geschnitten: Die Fläche der Seite deckt den Rand, nur die innere Hälfte hat eine Linie.
    private func notch(right: Bool) -> some View {
        Circle().fill(Palette.paper).frame(width: 18, height: 18)
            .overlay(Circle().trim(from: 0, to: 0.5).rotation(.degrees(right ? 90 : -90)).stroke(Palette.hair, lineWidth: Palette.rule))
            .accessibilityHidden(true)
    }
}

/// Zurückgelegte Strecke: Linie im Maßstab, am Ende das Flugzeug.
struct RouteTrace: View {
    let share: Double

    var body: some View {
        GeometryReader { geo in
            let ende = max(0, geo.size.width - 22) * CGFloat(min(1, max(0, share)))
            HStack(spacing: 4) {
                Capsule().fill(Palette.runwayPast).frame(width: ende, height: 4)
                Image(systemName: "airplane").resizable().scaledToFit().frame(width: 18, height: 18).foregroundStyle(Palette.ink)
            }
            .frame(height: geo.size.height)
        }
        .frame(height: 20)
        .accessibilityHidden(true)
    }
}

/// Strichcode einer Bordkarte mit grüner Leselinie, gezeichnet statt Symbol.
struct BarcodeArt: View {
    private static let widths: [CGFloat] = [1.5, 2.5, 1.5, 4, 1.5, 1.5, 2.5, 4, 2.5, 1.5]

    var body: some View {
        Canvas { ctx, size in
            var x: CGFloat = 8, i = 0
            while x < size.width - 10 {
                let w = Self.widths[(i * 7 + i / 5) % Self.widths.count]
                ctx.fill(Path(CGRect(x: x, y: 0, width: w, height: size.height)), with: .color(Palette.ink))
                x += 7
                i += 1
            }
            ctx.fill(Path(roundedRect: CGRect(x: 0, y: size.height / 2 - 1, width: size.width, height: 2), cornerRadius: 1), with: .color(Palette.accent))
        }
        .accessibilityHidden(true)
    }
}

/// Leere Bordkarte: gestrichelter Rand, Striche statt Kürzel.
struct EmptyPass: View {
    var body: some View {
        HStack(spacing: 0) {
            HStack {
                Text(verbatim: "– – –")
                Spacer(minLength: 8)
                Image(systemName: "airplane").font(.system(size: 22))
                Spacer(minLength: 8)
                Text(verbatim: "– – –")
            }
            .font(Typo.light(30, .title))
            .padding(.horizontal, 20)
            Line().stroke(Palette.runwayAhead, style: StrokeStyle(lineWidth: 1.5, dash: [5, 5])).frame(width: 2)
            Image(systemName: "barcode.viewfinder").font(.system(size: 34, weight: .light)).frame(width: 92)
        }
        .foregroundStyle(Palette.muted)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .frame(height: 150)
        .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous)
            .stroke(Palette.runwayAhead, style: StrokeStyle(lineWidth: 1.5, dash: [7, 6])))
        .accessibilityHidden(true)
    }

    private struct Line: Shape {
        func path(in rect: CGRect) -> Path {
            var p = Path()
            p.move(to: CGPoint(x: rect.midX, y: rect.minY + 14))
            p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY - 14))
            return p
        }
    }
}

/// Kennzeichnung „BEISPIEL“ (Freigabetest: Beispieldaten dürfen nie wie echte aussehen).
struct SampleTag: View {
    var body: some View {
        Text(T("sample.tag"))
            .font(Typo.label)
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
            Text(text).font(Typo.text(13, .semibold, .caption)).foregroundStyle(color).fixedSize(horizontal: false, vertical: true)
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
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 10))
        layout { content }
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
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.top, 6).padding(.bottom, 10)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Knopf im Stil: Block, vollflächig (Haupt) oder umrandet.
struct BlockButtonStyle: ButtonStyle {
    var outlined = false

    func makeBody(configuration: Configuration) -> some View { BlockButton(configuration: configuration, outlined: outlined) }
}

private struct BlockButton: View {
    let configuration: ButtonStyleConfiguration
    let outlined: Bool
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        configuration.label
            // Blindprüfung 3: schlanker Hauptknopf; Zweitaktionen als Textverweis ohne Rahmen.
            .font(Typo.text(16, outlined ? .regular : .semibold, .headline))
            .multilineTextAlignment(.center).padding(.horizontal, outlined ? 0 : 16).padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: outlined ? 44 : 56)
            .foregroundStyle(outlined ? Palette.accent : isEnabled ? Palette.onAccent : Palette.disabledInk)
            // Gesperrt bleibt lesbar: eigene Farben statt Durchsichtigkeit.
            .background(outlined ? Color.clear : isEnabled ? Palette.accent : Palette.disabled, in: Capsule())
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

/// Zeile, deren Teile bei sehr großer Schrift untereinander stehen statt sich zu quetschen.
struct FlexRow<Content: View>: View {
    var alignment: VerticalAlignment = .center
    var spacing: CGFloat = 12
    @ViewBuilder let content: () -> Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                                                  : AnyLayout(HStackLayout(alignment: alignment, spacing: spacing))
        layout(content).frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Dehnt sich nur nebeneinander aus, untereinander verschwindet es.
struct FlexGap: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if !typeSize.isAccessibilitySize { Spacer(minLength: 8) }
    }
}

/// Bordkarte im Detail: dieselbe Karte mit Abriss wie auf dem Start, 180 pt hoch. Links Abflug, rechts Ankunft, dazwischen die Bahn.
struct DetailPass: View {
    let flight: Flight
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        BoardingPassCard {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 14) { seite(true); seite(false) }
            } else {
                VStack(spacing: 10) {
                    HStack(alignment: .top, spacing: 8) { seite(true); Spacer(minLength: 0); seite(false) }
                    Spacer(minLength: 0)
                    RunwayLine(progress: RunwayLine.enRoute(departure: flight.departure, arrival: flight.arrival, now: .now))
                }
                .frame(minHeight: 156)
            }
        } stub: {
            VStack(alignment: typeSize.isAccessibilitySize ? .leading : .center, spacing: 8) {
                feld(T("detail.gate"), flight.gate)
                feld(T("detail.seat"), flight.seat)
                feld(T("detail.terminal"), flight.terminal)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Kürzel und Zeit; bei Verspätung darunter, was geplant war.
    private func seite(_ abflug: Bool) -> some View {
        let links = abflug || typeSize.isAccessibilitySize
        let tz = (abflug ? flight.originAirport : flight.destinationAirport)?.timeZone
        let late = abflug ? flight.departureDelayMinutes : flight.arrivalDelayMinutes
        return VStack(alignment: links ? .leading : .trailing, spacing: 0) {
            Text(abflug ? flight.origin : flight.destination).font(Typo.text(17)).foregroundStyle(Palette.muted)
            Text((abflug ? flight.departure : flight.arrival).clock(in: tz)).font(Typo.light(34)).foregroundStyle(Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.6)
            FieldLabel(text: T(abflug ? "detail.departure" : "detail.arrival"))
            if late >= 15 {
                Text(T("detail.planned", (abflug ? flight.scheduledDeparture : flight.scheduledArrival).clock(in: tz)))
                    .font(Typo.text(13, .semibold, .caption)).foregroundStyle(Palette.signal)
                Text("+" + late.hoursMinutes).font(Typo.text(13, .semibold, .caption)).foregroundStyle(Palette.signal)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func feld(_ label: String, _ value: String) -> some View {
        VStack(alignment: typeSize.isAccessibilitySize ? .leading : .center, spacing: 1) {
            FieldLabel(text: label)
            Text(value.isEmpty ? "–" : value).font(Typo.mono(17)).foregroundStyle(Palette.ink).lineLimit(1).minimumScaleFactor(0.6)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Eingabefeld mit gut lesbarem Platzhalter (der von iOS ist zu blass).
struct ClearField: View {
    let title: String
    @Binding var text: String
    let axis: Axis

    init(_ title: String, text: Binding<String>, axis: Axis = .horizontal) {
        self.title = title
        _text = text
        self.axis = axis
    }

    var body: some View { TextField(title, text: $text, prompt: Text(title).foregroundStyle(Palette.muted), axis: axis) }
}
