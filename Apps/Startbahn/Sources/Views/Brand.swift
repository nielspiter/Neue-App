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

/// Umriss einer Bordkarte mit Abriss: zwei Kerben oben und unten über der Lochlinie. Ein Rand läuft auch um die Kerben.
struct TicketShape: Shape {
    /// Breite des Abschnitts rechts der Lochlinie.
    let stub: CGFloat
    var radius: CGFloat = Palette.radius
    static let notch: CGFloat = 7

    func path(in r: CGRect) -> Path {
        let n = Self.notch, x = r.maxX - stub, c = min(radius, r.height / 2)
        var p = Path()
        p.move(to: CGPoint(x: r.minX + c, y: r.minY))
        p.addLine(to: CGPoint(x: x - n, y: r.minY))
        p.addArc(center: CGPoint(x: x, y: r.minY), radius: n, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: true)
        p.addLine(to: CGPoint(x: r.maxX - c, y: r.minY))
        p.addArc(center: CGPoint(x: r.maxX - c, y: r.minY + c), radius: c, startAngle: .degrees(270), endAngle: .degrees(360), clockwise: false)
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - c))
        p.addArc(center: CGPoint(x: r.maxX - c, y: r.maxY - c), radius: c, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        p.addLine(to: CGPoint(x: x + n, y: r.maxY))
        p.addArc(center: CGPoint(x: x, y: r.maxY), radius: n, startAngle: .degrees(360), endAngle: .degrees(180), clockwise: true)
        p.addLine(to: CGPoint(x: r.minX + c, y: r.maxY))
        p.addArc(center: CGPoint(x: r.minX + c, y: r.maxY - c), radius: c, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
        p.addLine(to: CGPoint(x: r.minX, y: r.minY + c))
        p.addArc(center: CGPoint(x: r.minX + c, y: r.minY + c), radius: c, startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
        p.closeSubpath()
        return p
    }
}

/// Angaben hintereinander mit Punkt dazwischen. Passt das nicht in eine Zeile, stehen sie in zweien oder untereinander; nie endet eine
/// Zeile mit einem losen Punkt.
struct DotText: View {
    let parts: [String]

    init(_ parts: [String]) { self.parts = parts.filter { !$0.isEmpty } }

    /// Die Fassung in zwei Zeilen; bis zu zwei Angaben stehen gleich untereinander.
    static func lines(_ parts: [String]) -> [String] {
        guard parts.count > 2 else { return parts }
        let half = (parts.count + 1) / 2
        return [parts.prefix(half), parts.dropFirst(half)].map { $0.joined(separator: " · ") }
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            Text(parts.joined(separator: " · ")).lineLimit(1)
            VStack(alignment: .leading, spacing: 0) { ForEach(Self.lines(parts), id: \.self) { Text($0).lineLimit(1) } }
            VStack(alignment: .leading, spacing: 0) {
                ForEach(parts, id: \.self) { Text($0).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true) }
            }
        }
    }
}

/// Umstieg: maßstäbliche Linie von der Ankunft bis zum Abflug. Grau ist, was Weg und Gateschluss brauchen, grün die Reserve bis zum Abflug.
/// Reicht die Zeit nicht, ist die Linie so lang wie der Mindestumstieg: Am Strich geht der Anschluss, dahinter gestrichelt, was fehlt.
struct ConnectionStrip: View {
    let title: String
    let connection: Plan.Connection
    @Environment(\.dynamicTypeSize) private var typeSize
    var arrival: Date
    var next: Flight
    var timeZone: TimeZone?

    /// Anteil der Reserve an der ganzen Umsteigezeit.
    static func share(_ c: Plan.Connection) -> Double {
        c.gapMinutes > 0 ? min(1, max(0, Double(c.spareMinutes) / Double(c.gapMinutes))) : 0
    }

    /// Stelle des Abflugs auf der zu kurzen Linie. Vom fehlenden Rest bleiben immer ein paar Striche zu sehen.
    static func cut(_ c: Plan.Connection, width: CGFloat) -> CGFloat {
        guard c.needMinutes > 0 else { return 0 }
        return max(0, min(width - 18, width * CGFloat(max(0, c.gapMinutes)) / CGFloat(c.needMinutes)))
    }

    /// Kommt der erste Flug an einem anderen Tag an als der Anschluss geht, steht der Tag dabei.
    static func arrivalLabel(_ arrival: Date, next: Date, in tz: TimeZone?) -> String {
        let sameDay = arrival.day(.dateTime.year().month().day(), in: tz) == next.day(.dateTime.year().month().day(), in: tz)
        return arrival <= next || sameDay ? T("conn.arrive") : T("conn.arrive") + " " + arrival.shortDay(in: tz)
    }

    var body: some View {
        let good = connection.buffer != .missed
        let need = connection.gapMinutes - connection.spareMinutes
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 8) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) { kopf.lineLimit(1); Spacer(minLength: 0); dauer.lineLimit(1) }
                    VStack(alignment: .leading, spacing: 2) { kopf; dauer }
                }
                reserve(good: good, need: need)
                if good {
                    GeometryReader { geo in
                        ZStack(alignment: .trailing) {
                            Capsule().fill(Palette.runwayAhead)
                            Capsule().fill(Palette.good).frame(width: max(8, geo.size.width * CGFloat(Self.share(connection))))
                        }
                    }
                    .frame(height: 8)
                } else {
                    shortLine
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityHint(T("conn.assume", connection.walkMinutes, Plan.gateCloseMinutes))
            FlexRow(alignment: .top, spacing: 8) {
                moment(arrival, Self.arrivalLabel(arrival, next: next.departure, in: timeZone), .leading)
                FlexGap()
                // Der Anschlussflug steht nur hier und öffnet sich mit einem Tipp.
                NavigationLink(value: next.uuid) {
                    moment(next.departure, next.displayNumber + " " + next.route, typeSize.isAccessibilitySize ? .leading : .trailing)
                        .frame(minHeight: 44, alignment: .top).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("connectingFlight")
            }
        }
    }

    private func reserve(good: Bool, need: Int) -> some View {
        Group {
            if good {
                // Zahl in Grün, der Bezug dahinter in Tinte.
                Text(T("conn.reserve", connection.spareMinutes.hoursMinutes)).foregroundColor(Palette.good).font(Typo.text(15, .semibold))
                    + Text(" " + T("conn.after", need)).foregroundColor(Palette.ink).font(Typo.text(15))
            } else if connection.isGone {
                Text(T("conn.gone")).font(Typo.text(15, .semibold)).foregroundColor(Palette.danger)
            } else {
                // Was fehlt, zuerst und in Rot; der Bezug dahinter in Tinte. Vorgelesen kommt davor, was das heißt.
                shortText(missing: T("conn.short", connection.shortMinutes.hoursMinutes), need: T("conn.shortFor", need))
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func shortText(missing: String, need: String) -> some View {
        let first: Text = Text(missing).font(Typo.text(15, .semibold)).foregroundColor(Palette.danger)
        let second: Text = Text(verbatim: " " + need).font(Typo.text(15)).foregroundColor(Palette.ink)
        let spoken: String = [T("conn.missed"), missing + " " + need].joined(separator: ", ")
        let line: Text = first + second
        return line.accessibilityLabel(Text(spoken))
    }

    /// Die zu kurze Bahn: grau bis zum Abflug, dort ein Strich, dahinter gestrichelt der fehlende Rest.
    private var shortLine: some View {
        GeometryReader { geo in
            let x = Self.cut(connection, width: geo.size.width), y = geo.size.height / 2
            if x > 4 { Capsule().fill(Palette.runwayAhead).frame(width: x, height: 6).position(x: x / 2, y: y) }
            Path { p in
                p.move(to: CGPoint(x: x + 6, y: y))
                p.addLine(to: CGPoint(x: geo.size.width, y: y))
            }
            .stroke(Palette.danger, style: StrokeStyle(lineWidth: 3, dash: [7, 4]))
            Rectangle().fill(Palette.ink).frame(width: 2, height: 18).position(x: x + 1, y: y)
        }
        .frame(height: 18)
        .accessibilityHidden(true)
    }

    private var kopf: some View { Text(title).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink) }
    /// Ist der Anschluss weg, gibt es keine Umsteigezeit mehr zu nennen.
    private var dauer: some View {
        Text(connection.isGone ? "" : connection.gapMinutes.hoursMinutes).font(Typo.text(17, .semibold, .headline).monospacedDigit()).foregroundStyle(Palette.ink)
    }

    private func moment(_ d: Date, _ label: String, _ align: HorizontalAlignment) -> some View {
        VStack(alignment: align, spacing: 2) {
            Text(d.clock(in: timeZone)).font(Typo.text(15, .semibold).monospacedDigit()).foregroundStyle(Palette.ink)
            Text(label).font(Typo.text(13, .regular, .caption)).foregroundStyle(Palette.muted)
                .multilineTextAlignment(align == .leading ? .leading : .trailing).fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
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
    var plane: CGFloat = 22

    /// Fortschritt auf der Strecke nach den eingetragenen Zeiten.
    static func enRoute(departure: Date, arrival: Date, now: Date) -> Double {
        guard arrival > departure else { return now < departure ? 0 : 1 }
        return min(1, max(0, now.timeIntervalSince(departure) / arrival.timeIntervalSince(departure)))
    }

    var body: some View {
        GeometryReader { geo in
            let nose = plane + max(0, geo.size.width - plane) * CGFloat(min(1, max(0, share)))
            ZStack(alignment: .leading) {
                if nose - plane - 6 > 4 { Capsule().fill(Palette.ink).frame(width: nose - plane - 6, height: 4) }
                if ahead, geo.size.width - nose - 4 > 4 {
                    Capsule().fill(Palette.runwayAhead).frame(width: geo.size.width - nose - 4, height: 4).offset(x: nose + 4)
                }
                Image(systemName: "airplane").resizable().scaledToFit().frame(width: plane, height: plane).foregroundStyle(Palette.ink)
                    .offset(x: nose - plane)
            }
            .frame(height: geo.size.height)
        }
        .frame(minHeight: plane)
        .accessibilityHidden(true)
    }
}

/// Leere Bordkarte: Platz für zwei Kürzel, darunter blass der Code, mit dem sie sich füllt.
struct EmptyPass: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Bei größter Schrift bleibt nur der obere Teil, damit beide Knöpfe ohne Rollen da sind.
        if typeSize.isAccessibilitySize {
            codes.frame(height: 96)
                .background {
                    RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).fill(Palette.card)
                    RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).strokeBorder(Palette.hair, lineWidth: Palette.rule)
                }
                .accessibilityHidden(true)
        } else {
            AddPass { codes.frame(height: 110) } bottom: { CodeArt(color: Palette.ghost).frame(height: 151) }
                .accessibilityHidden(true)
        }
    }

    private var codes: some View {
        HStack {
            blank
            Spacer(minLength: 8)
            Image(systemName: "airplane").resizable().scaledToFit().frame(width: 28, height: 28).foregroundStyle(Palette.ghost)
            Spacer(minLength: 8)
            blank
        }
        .padding(.horizontal, 26)
    }

    private var blank: some View {
        HStack(spacing: 12) {
            ForEach(0..<3, id: \.self) { _ in Capsule().fill(Palette.ghost).frame(width: 18, height: 2.5) }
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

/// Zeile eines Eingabe-Blatts: Haarlinie, Bezeichnung links, Eingabe rechts; bei sehr großer Schrift untereinander. Mit Linie 54 pt hoch.
struct SheetRow<Value: View>: View {
    let label: String
    @ViewBuilder let value: () -> Value

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().fill(Palette.hair).frame(height: 1).accessibilityHidden(true)
            FlexRow(spacing: 12) {
                Text(label).font(Typo.text(17)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                FlexGap()
                value()
            }
            .padding(.vertical, 4).frame(minHeight: 53)
        }
    }
}

/// Großer Seitentitel (Hepta Slab), linksbündig, ohne Begrüßung.
struct PageTitle: View {
    let text: String
    var size: CGFloat = 32
    /// Darunter folgt noch eine Zeile, die dazugehört.
    var tight = false
    var body: some View {
        Text(text).font(Typo.head(size * 0.94)).tracking(-0.4).foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.top, 4).padding(.bottom, tight ? 0 : 10)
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
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        configuration.label
            // Blindprüfung 3: schlanker Hauptknopf; Zweitaktionen als Textverweis ohne Rahmen.
            .font(Typo.text(17, .semibold, .headline))
            // Höchstens 34 pt.
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .multilineTextAlignment(.center).padding(.horizontal, outlined ? 0 : 16).padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: outlined ? 44 : typeSize.isAccessibilitySize ? 84 : 56)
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
    /// Nummer, Flugzeit, Entfernung, Flugzeug.
    let notes: [String]
    let fields: [Field]
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        AddPass {
            VStack(alignment: .leading, spacing: big ? 4 : 10) {
                if big { line(from); line(to) } else {
                    HStack(alignment: .top, spacing: 8) { side(from, true); Spacer(minLength: 0); side(to, false) }
                }
                DotText(notes).font(Typo.label).foregroundStyle(Palette.muted).padding(.top, big ? 6 : 0)
            }
            .padding(.horizontal, 16).padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
        } bottom: {
            Group {
                if big {
                    VStack(spacing: 4) { ForEach(fields) { pair($0.label, $0.value.isEmpty ? "–" : $0.value) } }
                } else {
                    HStack(alignment: .top, spacing: 8) { ForEach(fields) { column($0) } }
                }
            }
            .padding(.horizontal, 16).padding(.vertical, 12)
        }
    }

    private func column(_ f: Field) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            FieldLabel(text: f.label)
            Text(f.value.isEmpty ? "–" : f.value).font(Typo.light(22, .title2)).foregroundStyle(Palette.ink).lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// Sehr große Schrift: Bezeichnung links, Wert rechts, eine Zeile.
    private func pair(_ label: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(label).font(Typo.text(17)).foregroundStyle(Palette.muted)
            Spacer(minLength: 0)
            Text(value).font(Typo.light(22, .body)).foregroundStyle(Palette.ink).multilineTextAlignment(.trailing)
        }
        .accessibilityElement(children: .combine)
    }

    /// Ein Ende der Strecke in einer Zeile. „Abflug“ und „Ankunft“ hört nur, wer sich die Seite vorlesen lässt.
    private func line(_ s: Side) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            pair(s.code, s.clock)
            ForEach(s.late, id: \.self) { Text($0).font(Typo.text(13, .semibold, .caption)).foregroundStyle(Palette.signal) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(([s.label, s.code, s.clock] + s.late).joined(separator: ", "))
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
            abs(minutes) >= 15 ? [T("detail.planned", planned.clock(in: tz)), (minutes > 0 ? "+" : "\u{2212}") + abs(minutes).hoursMinutes] : []
        }
        let a = f.originAirport?.timeZone, b = f.destinationAirport?.timeZone
        self.init(
            from: Side(code: f.origin, clock: f.departure.clock(in: a), label: T("detail.departure"),
                       late: late(f.departureDelayMinutes, f.scheduledDeparture, a)),
            to: Side(code: f.destination, clock: f.arrival.clock(in: b), label: T("detail.arrival"),
                     late: late(f.arrivalDelayMinutes, f.scheduledArrival, b)),
            notes: [f.displayNumber, f.durationMinutes.hoursMinutes, f.distanceKm.map { $0.whole + " km" } ?? "", f.aircraft],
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

    var body: some View { TextField(title, text: $text, prompt: Text(title).foregroundStyle(Palette.ghost), axis: axis) }
}
