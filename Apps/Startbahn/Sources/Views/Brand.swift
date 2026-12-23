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
    static let label = text(13, .regular, .caption)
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
                        .font(Typo.text(13, .semibold, .caption))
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
                    Text(FlightNumber.display(number))
                        .font(Typo.label).foregroundStyle(Palette.muted).lineLimit(1).minimumScaleFactor(0.6)
                    Spacer(minLength: 4)
                    Text(to).font(Typo.light(36)).lineLimit(1).minimumScaleFactor(0.5).layoutPriority(1)
                }
                HStack(alignment: .firstTextBaseline) {
                    // Die Abflugzeit steht schon groß darüber (Design-Abnahme D1), hier nur Dauer und Ankunft.
                    Text(Int(arr.timeIntervalSince(dep) / 60).hoursMinutes).font(Typo.label).foregroundStyle(Palette.muted).lineLimit(1).minimumScaleFactor(0.5)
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

/// Markenzeichen „Die Startbahn zählt“: Ein Strich ist eine Stunde, höchstens zwölf, in der letzten Stunde fünf Minuten.
/// Vor dem Flugzeug liegt nur, was noch bleibt; verbrauchte Striche verschwinden, die übrigen teilen sich die ganze Breite.
struct RunwayPlan: Equatable {
    /// Dauer eines Strichs in Sekunden.
    let unit: TimeInterval
    /// Striche, die noch da sind. 0 = Abflug.
    let count: Int
    /// Anteil des vordersten Strichs, der schon überrollt ist.
    let used: Double
    static let most = 12

    /// `rest`: Sekunden bis zum Abflug.
    init(rest: TimeInterval) {
        unit = rest <= 3600 ? 300 : 3600
        let units = min(Double(Self.most), max(0, rest / unit))
        // Winziger Abzug: Genau drei Stunden sind drei Striche, auch wenn die Rechnung 3,0000001 ergibt.
        count = Int((units - 1e-6).rounded(.up))
        used = max(0, Double(count) - units)
    }

    /// Stelle eines Zeitpunkts in Strichen ab Bahnanfang; `nil`, wenn er vorbei ist oder nicht mehr auf die Bahn passt.
    func place(_ before: TimeInterval) -> Double? {
        let at = Double(count) - before / unit
        return before > 0 && at >= used && at <= Double(count) ? at : nil
    }
}

/// Maße der Startbahn in einer Breite.
struct RunwayGeometry: Equatable {
    let plan: RunwayPlan
    let width: CGFloat
    static let plane: CGFloat = 28, key: CGFloat = 16, gap: CGFloat = 6

    /// Hier beginnen die Striche, davor steht das Flugzeug.
    var start: CGFloat { Self.plane + Self.gap }
    var length: CGFloat { max(1, width - Self.key - Self.gap - start) }
    var field: CGFloat { length / CGFloat(max(1, plan.count)) }
    func x(_ place: Double) -> CGFloat { start + CGFloat(place) * field }
    var planeX: CGFloat { plan.count == 0 ? length : CGFloat(plan.used) * field }

    /// Sichtbare Striche als Anfang und Ende.
    var dashes: [ClosedRange<CGFloat>] {
        (0..<plan.count).compactMap { i in
            let from = max(x(Double(i)), x(plan.used)), to = x(Double(i + 1)) - Self.gap
            return to - from >= 2 ? from...to : nil
        }
    }
}

/// Schwelle der Bahn: vier Längsstreifen, wie auf einem echten Flughafen.
struct RunwayKeys: View {
    var body: some View {
        VStack(spacing: 3) {
            ForEach(0..<4, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 1).fill(Palette.accent).frame(width: RunwayGeometry.key, height: 3)
            }
        }
    }
}

struct RunwayLine: View {
    let plan: RunwayPlan
    var height: CGFloat = 40
    /// 0 = am Boden, 1 = über die Schwelle abgehoben.
    var lift: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let g = RunwayGeometry(plan: plan, width: geo.size.width)
            ZStack(alignment: .leading) {
                Canvas { ctx, size in
                    for d in g.dashes {
                        let box = CGRect(x: d.lowerBound, y: size.height / 2 - 2, width: d.upperBound - d.lowerBound, height: 4)
                        ctx.fill(Path(roundedRect: box, cornerRadius: 1.5), with: .color(Palette.runwayPast))
                    }
                }
                RunwayKeys().offset(x: geo.size.width - RunwayGeometry.key)
                Image(systemName: "airplane").resizable().scaledToFit()
                    .foregroundStyle(Palette.ink)
                    .frame(width: RunwayGeometry.plane, height: RunwayGeometry.plane)
                    .rotationEffect(.degrees(-12 * Double(lift)))
                    .offset(x: g.planeX + lift * (geo.size.width - g.planeX), y: -lift * height * 0.8)
                    .opacity(1 - Double(max(0, lift - 0.7) / 0.3))
            }
            .frame(height: geo.size.height)
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

/// Die Startbahn auf dem Start, in den letzten drei Stunden mit beschrifteten Marken. Beim Abflug hebt das Flugzeug einmal ab,
/// danach zeigt eine durchgehende Linie die Strecke von Kürzel zu Kürzel.
struct DepartureRunway: View {
    struct Mark: Equatable, Identifiable {
        let label: String
        let clock: String
        /// Stelle in Strichen ab Bahnanfang.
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
    private var plan: RunwayPlan { RunwayPlan(rest: flight.departure.timeIntervalSince(now)) }

    /// Nur eingetragene Zeiten, die noch kommen, und nur in den letzten drei Stunden. Die Abflugzeit steht schon groß darüber.
    static func marks(_ f: Flight, now: Date) -> [Mark] {
        let rest = f.departure.timeIntervalSince(now)
        guard rest > 0, rest <= 3 * 3600 else { return [] }
        let plan = RunwayPlan(rest: rest), tz = f.originAirport?.timeZone
        return [("runway.leave", f.leaveAt), ("runway.boarding", f.boardingAt)].compactMap { key, date -> Mark? in
            guard let date, let at = plan.place(f.departure.timeIntervalSince(date)) else { return nil }
            return Mark(label: T(key), clock: date.clock(in: tz), at: at)
        }
        .sorted { $0.at < $1.at }
    }

    /// Mitte jeder Beschriftung: nie über den Rand und nie über die nächste.
    static func centers(_ x: [CGFloat], width: CGFloat, label: CGFloat) -> [CGFloat] {
        var out: [CGFloat] = [], limit = width - label / 2
        for at in x.reversed() {
            let c = min(limit, max(label / 2, at))
            out.append(c)
            limit = c - label - 4
        }
        return out.reversed()
    }

    var body: some View {
        let inAir = route ?? flying
        let marks = Self.marks(flight, now: now)
        VStack(spacing: 2) {
            if inAir {
                RouteTrace(share: RouteTrace.enRoute(departure: flight.departure, arrival: flight.arrival, now: now), ahead: true)
                    .frame(height: 40)
                HStack { Text(flight.origin); Spacer(); Text(flight.destination) }
                    .font(Typo.text(13, .semibold, .caption)).foregroundStyle(Palette.muted)
            } else {
                RunwayLine(plan: plan, lift: lift)
                if !marks.isEmpty {
                    if typeSize.isAccessibilitySize {
                        VStack(alignment: .leading, spacing: 2) { ForEach(marks) { Text($0.label + " " + $0.clock) } }
                            .font(Typo.text(15).monospacedDigit()).foregroundStyle(Palette.ink).frame(maxWidth: .infinity, alignment: .leading)
                    } else {
                        labels(marks)
                    }
                }
            }
        }
        .animation(.easeInOut(duration: 0.4), value: inAir)
        .onChange(of: flying) { _, up in if up { takeOff() } else { route = nil; lift = 0 } }
    }

    /// Unter der Bahn: ein kurzer Strich an der Stelle, darunter Wort und Zeit.
    private func labels(_ marks: [Mark]) -> some View {
        GeometryReader { geo in
            let g = RunwayGeometry(plan: plan, width: geo.size.width)
            let x = marks.map { g.x($0.at) }
            let centers = Self.centers(x, width: geo.size.width, label: 112)
            ForEach(Array(marks.enumerated()), id: \.element.id) { i, m in
                RoundedRectangle(cornerRadius: 1).fill(Palette.accent).frame(width: 2, height: 12).position(x: x[i], y: 2)
                (Text(m.label + " ").font(Typo.text(13, .regular, .caption)).foregroundColor(Palette.muted)
                    + Text(m.clock).font(Typo.mono(13, .caption)).foregroundColor(Palette.ink))
                    .lineLimit(1).minimumScaleFactor(0.8)
                    .frame(width: 112)
                    .position(x: centers[i], y: 20)
            }
        }
        .frame(height: 30)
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

/// Verspätung auf derselben Bahn gemessen: drei Striche sind drei Stunden, dahinter die Schwelle. Erst wer sie erreicht, bekommt Geld.
struct DelayLine: View {
    let minutes: Int
    static let field: CGFloat = 34, plane: CGFloat = 16
    static var keys: CGFloat { 3 * field }

    /// Linke Kante des Flugzeugs: unter drei Stunden vor der Schwelle, ab genau 180 Minuten dahinter.
    static func planeX(_ minutes: Int) -> CGFloat {
        minutes >= 180 ? keys + RunwayGeometry.key + 6 : CGFloat(max(0, minutes)) / 180 * (keys - plane - 6)
    }

    var body: some View {
        let x = Self.planeX(minutes)
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .leading) {
                Canvas { ctx, size in
                    for i in 0..<3 {
                        let from = CGFloat(i) * Self.field, to = from + Self.field - 6
                        for part in [(from, min(to, x - 3), Palette.runwayPast), (max(from, x + Self.plane + 3), to, Palette.runwayAhead)] where part.1 - part.0 >= 2 {
                            ctx.fill(Path(roundedRect: CGRect(x: part.0, y: size.height / 2 - 2, width: part.1 - part.0, height: 4), cornerRadius: 1.5), with: .color(part.2))
                        }
                    }
                }
                RunwayKeys().offset(x: Self.keys)
                Image(systemName: "airplane").resizable().scaledToFit().foregroundStyle(Palette.ink)
                    .frame(width: Self.plane, height: Self.plane).offset(x: x)
            }
            .frame(width: Self.keys + RunwayGeometry.key + 6 + Self.plane, height: 24)
            Text(verbatim: "3 h").font(Typo.label).foregroundStyle(Palette.muted)
                .frame(width: 48).offset(x: Self.keys + RunwayGeometry.key / 2 - 24)
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityHidden(true)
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

/// Geflogene Strecke: durchgehende Linie im Maßstab, am Ende das Flugzeug. `ahead` zeigt blass, was noch fehlt.
struct RouteTrace: View {
    let share: Double
    var ahead = false

    /// Fortschritt auf der Strecke nach den eingetragenen Zeiten.
    static func enRoute(departure: Date, arrival: Date, now: Date) -> Double {
        guard arrival > departure else { return now < departure ? 0 : 1 }
        return min(1, max(0, now.timeIntervalSince(departure) / arrival.timeIntervalSince(departure)))
    }

    var body: some View {
        GeometryReader { geo in
            let ende = max(0, geo.size.width - 26) * CGFloat(min(1, max(0, share)))
            HStack(spacing: 4) {
                Capsule().fill(Palette.runwayPast).frame(width: ende, height: 4)
                Image(systemName: "airplane").resizable().scaledToFit().frame(width: 18, height: 18).foregroundStyle(Palette.ink)
                if ahead { Capsule().fill(Palette.runwayAhead).frame(height: 4) }
            }
            .frame(height: geo.size.height)
        }
        .frame(minHeight: 20)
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

/// Leere Bordkarte: Platz für zwei Kürzel, darunter der Strichcode, mit dem sie sich füllt.
struct EmptyPass: View {
    var body: some View {
        AddPass {
            HStack {
                Text(verbatim: "– – –")
                Spacer(minLength: 8)
                Image(systemName: "airplane").font(.system(size: 24))
                Spacer(minLength: 8)
                Text(verbatim: "– – –")
            }
            .font(.custom("Outfit-Light", fixedSize: 44))
            .foregroundStyle(Palette.ghost)
            .lineLimit(1).minimumScaleFactor(0.6)
            .padding(.horizontal, 24)
            .frame(height: 112)
        } bottom: {
            BarcodeArt().frame(height: 40).padding(.horizontal, 24).padding(.vertical, 14)
        }
        .accessibilityHidden(true)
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
            .font(Typo.text(13, .semibold, .caption))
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

/// Bordkarte in voller Breite (Detail, Begrüßung): oben Abflug und Ankunft groß, unter der Lochlinie der Abriss mit drei Angaben.
struct WidePass: View {
    struct Side {
        let code: String
        let clock: String
        let label: String
        /// Bei Verspätung: was geplant war und wie viel später.
        var late: [String] = []
    }

    struct Field: Identifiable {
        let label: String
        let value: String
        var id: String { label }
    }

    let from: Side
    let to: Side
    let note: String
    let fields: [Field]
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        AddPass {
            VStack(alignment: .leading, spacing: 10) {
                if big { side(from, true); side(to, true) } else {
                    HStack(alignment: .top, spacing: 8) { side(from, true); Spacer(minLength: 0); side(to, false) }
                }
                Text(note).font(Typo.label).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 18).padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
        } bottom: {
            FlexRow(alignment: .top, spacing: 8) {
                ForEach(fields) { f in
                    VStack(alignment: .leading, spacing: 1) {
                        FieldLabel(text: f.label)
                        Text(f.value.isEmpty ? "–" : f.value).font(Typo.light(22, .title2)).foregroundStyle(Palette.ink)
                            .lineLimit(1).minimumScaleFactor(0.6)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.horizontal, 18).padding(.vertical, 14)
        }
    }

    private func side(_ s: Side, _ leading: Bool) -> some View {
        VStack(alignment: leading ? .leading : .trailing, spacing: 0) {
            Text(s.code).font(Typo.text(17)).foregroundStyle(Palette.muted)
            Text(s.clock).font(Typo.light(34)).foregroundStyle(Palette.ink).lineLimit(1).minimumScaleFactor(0.6)
            FieldLabel(text: s.label)
            ForEach(s.late, id: \.self) { Text($0).font(Typo.text(13, .semibold, .caption)).foregroundStyle(Palette.signal) }
        }
        .accessibilityElement(children: .combine)
    }
}

extension WidePass {
    init(flight f: Flight) {
        func late(_ minutes: Int, _ planned: Date, _ tz: TimeZone?) -> [String] {
            minutes >= 15 ? [T("detail.planned", planned.clock(in: tz)), "+" + minutes.hoursMinutes] : []
        }
        let a = f.originAirport?.timeZone, b = f.destinationAirport?.timeZone
        self.init(
            from: Side(code: f.origin, clock: f.departure.clock(in: a), label: T("detail.departure"),
                       late: late(f.departureDelayMinutes, f.scheduledDeparture, a)),
            to: Side(code: f.destination, clock: f.arrival.clock(in: b), label: T("detail.arrival"),
                     late: late(f.arrivalDelayMinutes, f.scheduledArrival, b)),
            note: [f.durationMinutes.hoursMinutes, f.aircraft].filter { !$0.isEmpty }.joined(separator: " · "),
            fields: [Field(label: T("detail.gate"), value: f.gate), Field(label: T("detail.seat"), value: f.seat),
                     Field(label: T("detail.terminal"), value: f.terminal)]
        )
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
